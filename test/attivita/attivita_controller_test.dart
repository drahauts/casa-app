import 'dart:async';

import 'package:casa/allegati/allegato.dart';
import 'package:casa/attivita/attivita.dart';
import 'package:casa/attivita/attivita_controller.dart';
import 'package:casa/core/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  test('completate seguono completa, annulla, modifica ed elimina', () async {
    final repo = FakeAttivitaRepository([attivitaDiProva('a', 'Prima')]);
    final controller = AttivitaController(
      repository: repo,
      allegati: FakeAllegatiRepository(),
    );
    await controller.carica();
    await controller.caricaCompletate();
    await controller.segnaFatta(controller.aperte.single);
    expect(controller.aperte, isEmpty);
    expect(controller.completate.single.id, 'a');
    await controller.salva(id: 'a', titolo: 'Modificata');
    expect(controller.completate.single.titolo, 'Modificata');
    await controller.annullaFatta(controller.completate.single);
    expect(controller.completate, isEmpty);
    expect(controller.aperte.single.titolo, 'Modificata');
    await controller.segnaFatta(controller.aperte.single);
    await controller.elimina(controller.completate.single);
    expect(controller.completate, isEmpty);
    controller.dispose();
  });

  test(
    'lettura completate concorrente con completamento non perde attività',
    () async {
      final repo = _FatteInAttesa([attivitaDiProva('a', 'Prima')]);
      final controller = AttivitaController(
        repository: repo,
        allegati: FakeAllegatiRepository(),
      );
      await controller.carica();
      final lettura = controller.caricaCompletate();
      final stessaLettura = controller.caricaCompletate();
      expect(identical(lettura, stessaLettura), isTrue);
      await controller.segnaFatta(controller.aperte.single);
      repo.risposta.complete([]);
      await lettura;
      expect(controller.completate.single.id, 'a');
      expect(repo.chiamate, 2);
      controller.dispose();
    },
  );

  test('ordina prima le scadenze e mette in fondo quelle senza data', () async {
    final repo = FakeAttivitaRepository([
      attivitaDiProva('b', 'Senza data'),
      attivitaDiProva('a', 'Domani', scadenza: DateTime(2026, 11, 29)),
    ]);
    final controller = AttivitaController(
      repository: repo,
      allegati: FakeAllegatiRepository(),
    );
    await controller.carica();
    expect(controller.aperte.map((a) => a.id), ['a', 'b']);
  });

  test('toglie subito quando segna fatta e ripristina se fallisce', () async {
    final repo = FakeAttivitaRepository([attivitaDiProva('a', 'Rubinetto')]);
    final controller = AttivitaController(
      repository: repo,
      allegati: FakeAllegatiRepository(),
    );
    await controller.carica();
    repo.errore = AppException.nessunaConnessione;
    expect(await controller.segnaFatta(controller.aperte.single), isFalse);
    expect(controller.aperte.single.id, 'a');
    expect(controller.errore, 'Nessuna connessione');
  });

  test('elimina gli allegati prima di rimuovere attività', () async {
    final repo = FakeAttivitaRepository([attivitaDiProva('a', 'Rubinetto')]);
    final allegati = FakeAllegatiRepository();
    final controller = AttivitaController(repository: repo, allegati: allegati);
    await controller.carica();
    expect(await controller.elimina(controller.aperte.single), isTrue);
    expect(allegati.eliminaConTipo, TipoProprietario.attivita);
    expect(allegati.eliminaConId, 'a');
    expect(controller.aperte, isEmpty);
  });

  test('al primo caricamento con errore: errore e lista vuota', () async {
    final repo = FakeAttivitaRepository([])
      ..errore = AppException.nessunaConnessione;
    final controller = AttivitaController(
      repository: repo,
      allegati: FakeAllegatiRepository(),
    );
    await controller.carica();
    expect(controller.errore, 'Nessuna connessione');
    expect(controller.aperte, isEmpty);
    expect(controller.caricamento, isFalse);
  });

  test(
    'un caricamento che non risponde termina con errore di connessione',
    () async {
      final repo = FakeAttivitaRepository([])..attesa = Completer<void>();
      final controller = AttivitaController(
        repository: repo,
        allegati: FakeAllegatiRepository(),
        timeoutLettura: const Duration(milliseconds: 1),
      );

      await controller.carica();

      expect(controller.caricamento, isFalse);
      expect(controller.errore, 'Nessuna connessione');
      repo.attesa!.complete();
    },
  );

  test('un aggiornamento fallito non cancella la lista già mostrata', () async {
    final repo = FakeAttivitaRepository([attivitaDiProva('a', 'Rubinetto')]);
    final controller = AttivitaController(
      repository: repo,
      allegati: FakeAllegatiRepository(),
    );
    await controller.carica();
    repo.errore = AppException.nessunaConnessione;
    await controller.carica();
    expect(controller.aperte.single.id, 'a');
    expect(controller.errore, 'Nessuna connessione');
  });

  test('una nuova con scadenza va prima di quella senza', () async {
    final repo = FakeAttivitaRepository([attivitaDiProva('b', 'Senza data')]);
    final controller = AttivitaController(
      repository: repo,
      allegati: FakeAllegatiRepository(),
    );
    await controller.carica();
    final nuova = await controller.salva(
      titolo: 'Caldaia',
      scadenza: DateTime(2026, 12, 1),
    );
    expect(nuova?.id, 'nuova');
    expect(controller.aperte.map((a) => a.id), ['nuova', 'b']);
  });

  test('salva due volte di fila fa una sola chiamata', () async {
    final repo = FakeAttivitaRepository([])..attesa = Completer<void>();
    final controller = AttivitaController(
      repository: repo,
      allegati: FakeAllegatiRepository(),
    );
    final primo = controller.salva(titolo: 'Uno');
    await controller.salva(titolo: 'Due');
    repo.attesa!.complete();
    await primo;
    expect(repo.salvaChiamate, 1);
  });

  test('segna fatta la toglie prima che il repository risponda', () async {
    final repo = FakeAttivitaRepository([attivitaDiProva('a', 'Rubinetto')]);
    final controller = AttivitaController(
      repository: repo,
      allegati: FakeAllegatiRepository(),
    );
    await controller.carica();
    repo.attesa = Completer<void>();
    final segna = controller.segnaFatta(controller.aperte.single);
    expect(controller.aperte, isEmpty);
    repo.attesa!.complete();
    expect(await segna, isTrue);
    expect(repo.segnaChiamate, 1);
  });

  test('annulla la rimette aperta nello stesso posto', () async {
    final repo = FakeAttivitaRepository([
      attivitaDiProva('a', 'Prima', scadenza: DateTime(2026, 12, 1)),
      attivitaDiProva('b', 'Seconda', scadenza: DateTime(2026, 12, 2)),
      attivitaDiProva('c', 'Terza', scadenza: DateTime(2026, 12, 3)),
    ]);
    final controller = AttivitaController(
      repository: repo,
      allegati: FakeAllegatiRepository(),
    );
    await controller.carica();
    final seconda = controller.aperte[1];
    await controller.segnaFatta(seconda);
    expect(controller.aperte.map((a) => a.id), ['a', 'c']);
    await controller.annullaFatta(seconda);
    expect(controller.aperte.map((a) => a.id), ['a', 'b', 'c']);
  });
}

class _FatteInAttesa extends FakeAttivitaRepository {
  _FatteInAttesa(super.lista);
  final risposta = Completer<List<Attivita>>();
  int chiamate = 0;
  @override
  Future<List<Attivita>> fatte() {
    chiamate++;
    return chiamate == 1 ? risposta.future : super.fatte();
  }
}
