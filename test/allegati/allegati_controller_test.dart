import 'dart:async';
import 'dart:typed_data';

import 'package:casa/allegati/allegati_controller.dart';
import 'package:casa/allegati/allegato.dart';
import 'package:casa/allegati/file_scelto.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

FileScelto pdf(String nome) =>
    FileScelto.daFile(byte: Uint8List.fromList([1]), nome: nome);

void main() {
  test('senza proprietario conserva il file in attesa', () async {
    final repo = FakeAllegatiRepository();
    final controller = AllegatiController(
      repository: repo,
      tipo: TipoProprietario.attivita,
    );
    await controller.carica();
    await controller.aggiungi(pdf('uno.pdf'));
    expect(repo.chiamateCarica, 0);
    expect(controller.inAttesa, hasLength(1));
  });

  test('carica senza proprietario non interroga il repository', () async {
    final repo = FakeAllegatiRepository();
    final controller = AllegatiController(
      repository: repo,
      tipo: TipoProprietario.spesa,
    );
    await controller.carica();
    expect(repo.chiamateLettura, 0);
    expect(controller.salvati, isEmpty);
  });

  test('aggiunge subito se il proprietario esiste già', () async {
    final repo = FakeAllegatiRepository();
    final controller = AllegatiController(
      repository: repo,
      tipo: TipoProprietario.spesa,
      proprietarioId: 's1',
    );
    await controller.aggiungi(pdf('ricevuta.pdf'));
    expect(repo.chiamateCarica, 1);
    expect(controller.salvati.single.nomeFile, 'ricevuta.pdf');
  });

  test('collega i file in ordine e conserva quello che fallisce', () async {
    final repo = FakeAllegatiRepository()..fallisciAlla = 2;
    final controller = AllegatiController(
      repository: repo,
      tipo: TipoProprietario.attivita,
    );
    await controller.aggiungi(pdf('uno.pdf'));
    await controller.aggiungi(pdf('due.pdf'));
    expect(await controller.collegaA('t1'), isFalse);
    expect(controller.salvati, hasLength(1));
    expect(controller.inAttesa.single.nome, 'due.pdf');
    expect(controller.errore, 'Nessuna connessione');
    repo.fallisciAlla = null;
    expect(await controller.collegaA('t1'), isTrue);
    expect(repo.chiamateCarica, 3);
    expect(controller.salvati, hasLength(2));
  });

  test('ignora un secondo tocco mentre il caricamento è occupato', () async {
    final repo = FakeAllegatiRepository()..attesa = Completer<void>();
    final controller = AllegatiController(
      repository: repo,
      tipo: TipoProprietario.attivita,
      proprietarioId: 't1',
    );
    final primo = controller.aggiungi(pdf('uno.pdf'));
    await Future<void>.delayed(Duration.zero);
    await controller.aggiungi(pdf('due.pdf'));
    repo.attesa!.complete();
    await primo;
    expect(repo.chiamateCarica, 1);
  });

  Allegato salvato(String id, String mime) => Allegato(
    id: id,
    path: 'h/$id.${mime == 'application/pdf' ? 'pdf' : 'jpg'}',
    nomeFile: '$id.file',
    tipoMime: mime,
    dimensione: 10,
    caricatoIl: DateTime(2026),
  );

  test("elimina chiama il repository e toglie l'allegato", () async {
    final repo = FakeAllegatiRepository()
      ..lista.add(salvato('a1', 'application/pdf'));
    final controller = AllegatiController(
      repository: repo,
      tipo: TipoProprietario.attivita,
      proprietarioId: 't1',
    );
    await controller.carica();
    expect(await controller.elimina(controller.salvati.single), isTrue);
    expect(repo.chiamateElimina, 1);
    expect(controller.salvati, isEmpty);
  });

  test('le miniature si chiedono solo per le foto', () async {
    final repo = FakeAllegatiRepository()
      ..lista.addAll([
        salvato('f1', 'image/jpeg'),
        salvato('p1', 'application/pdf'),
      ]);
    final controller = AllegatiController(
      repository: repo,
      tipo: TipoProprietario.attivita,
      proprietarioId: 't1',
    );
    await controller.carica();
    expect(repo.ultimiPercorsiFirmati, ['h/f1.jpg']);
    expect(controller.miniature, {'f1': 'https://foto.test/h/f1.jpg'});
  });

  test('se le miniature falliscono il collegamento resta riuscito', () async {
    final repo = FakeAllegatiRepository()..firmaFallisce = true;
    final controller = AllegatiController(
      repository: repo,
      tipo: TipoProprietario.attivita,
    );
    await controller.aggiungi(pdf('uno.pdf'));
    expect(await controller.collegaA('t1'), isTrue);
    expect(controller.errore, isNull);
    expect(controller.salvati, hasLength(1));
  });

  test(
    'url di una foto senza miniatura la chiede; un errore dà null',
    () async {
      final repo = FakeAllegatiRepository()..firmaFallisce = true;
      final controller = AllegatiController(
        repository: repo,
        tipo: TipoProprietario.attivita,
        proprietarioId: 't1',
      );
      final foto = salvato('f1', 'image/jpeg');
      expect(await controller.url(foto), isNull);
      repo.firmaFallisce = false;
      expect(await controller.url(foto), 'https://foto.test/h/f1.jpg');
    },
  );
}
