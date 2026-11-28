import 'dart:async';

import 'package:casa/core/app_exception.dart';
import 'package:casa/core/categoria_spesa.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/spese/spese_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

Spesa _spesa(String id, DateTime scadenza, {bool stimata = false}) => Spesa(
  id: id,
  titolo: 'Spesa $id',
  importo: 84,
  categoria: CategoriaSpesa.luce,
  scadenza: scadenza,
  importoStimato: stimata,
);

BozzaSpesa _bozza(DateTime scadenza, {String titolo = 'Nuova'}) => BozzaSpesa(
  titolo: titolo,
  importo: 10,
  categoria: CategoriaSpesa.altro,
  scadenza: scadenza,
);

void main() {
  late FakeSpeseRepository repo;
  late SpeseController controller;

  setUp(() {
    repo = FakeSpeseRepository(
      spese: [
        _spesa('b', DateTime(2026, 12, 1)),
        _spesa('a', DateTime(2026, 11, 1)),
      ],
    );
    controller = SpeseController(
      repository: repo,
      homeId: 'h1',
      adesso: () => DateTime(2026, 11, 26, 10),
    );
  });

  test('oggi viene dall\'orologio iniettato', () {
    expect(controller.oggi, DateTime(2026, 11, 26, 10));
  });

  test('carica: caricamento da true a false, lista per scadenza', () async {
    expect(controller.caricamento, isTrue);

    await controller.carica();

    expect(controller.caricamento, isFalse);
    expect(controller.errore, isNull);
    expect(controller.spese.map((s) => s.id), ['a', 'b']);
  });

  test('carica con errore → messaggio, lista di prima', () async {
    await controller.carica();
    repo.erroreLettura = AppException.nessunaConnessione;

    await controller.carica();

    expect(controller.errore, 'Nessuna connessione');
    expect(controller.caricamento, isFalse);
    expect(controller.spese, hasLength(2));
  });

  test(
    'un caricamento che non risponde termina con errore di connessione',
    () async {
      repo.attesa = Completer<void>();
      final controllerConTimeout = SpeseController(
        repository: repo,
        homeId: 'h1',
        timeoutLettura: const Duration(milliseconds: 1),
      );

      await controllerConTimeout.carica();

      expect(controllerConTimeout.caricamento, isFalse);
      expect(controllerConTimeout.errore, 'Nessuna connessione');
      repo.attesa!.complete();
    },
  );

  test('carica di nuovo dopo un errore: l\'errore sparisce', () async {
    repo.erroreLettura = AppException.nessunaConnessione;
    await controller.carica();
    repo.erroreLettura = null;

    await controller.carica();

    expect(controller.errore, isNull);
  });

  test('crea: la spesa nuova entra nella lista, in ordine', () async {
    await controller.carica();

    final nuova = await controller.crea(_bozza(DateTime(2026, 11, 15)));

    expect(repo.ultimaCasa, 'h1');
    expect(controller.spese.map((s) => s.id), ['a', nuova.id, 'b']);
  });

  test('crea con errore → lancia, lista invariata', () async {
    await controller.carica();
    repo.errore = AppException.nessunaConnessione;

    await expectLater(
      controller.crea(_bozza(DateTime(2026, 11, 15))),
      throwsA(isA<AppException>()),
    );
    expect(controller.spese, hasLength(2));
  });

  group('modifica di una spesa stimata', () {
    late Spesa stimata;

    setUp(() async {
      stimata = _spesa('c', DateTime(2026, 11, 20), stimata: true);
      repo.spese.add(stimata);
      await controller.carica();
    });

    test('cambiando solo il titolo resta stimata', () async {
      final bozza = BozzaSpesa.da(stimata);
      await controller.modifica(
        stimata,
        BozzaSpesa(
          titolo: 'Luce di novembre',
          importo: bozza.importo,
          categoria: bozza.categoria,
          scadenza: bozza.scadenza,
        ),
      );

      expect(repo.ultimoStimato, isTrue);
      expect(
        controller.spese.firstWhere((s) => s.id == 'c').titolo,
        'Luce di novembre',
      );
    });

    test('cambiando l\'importo non è più stimata', () async {
      await controller.modifica(
        stimata,
        BozzaSpesa(
          titolo: stimata.titolo,
          importo: 91.3,
          categoria: stimata.categoria,
          scadenza: stimata.scadenza,
        ),
      );

      expect(repo.ultimoStimato, isFalse);
      expect(
        controller.spese.firstWhere((s) => s.id == 'c').importoStimato,
        isFalse,
      );
    });

    test('spostando la scadenza la lista si riordina', () async {
      await controller.modifica(stimata, _bozza(DateTime(2027, 1, 1)));

      expect(controller.spese.map((s) => s.id), ['a', 'b', 'c']);
    });
  });

  test('segnaPagata toglie la spesa, annullaPagata la rimette', () async {
    await controller.carica();
    final a = controller.spese.first;

    final pagata = await controller.segnaPagata(a);
    expect(pagata.pagata, isTrue);
    expect(controller.spese.map((s) => s.id), ['b']);

    await controller.annullaPagata(pagata);
    expect(controller.spese.map((s) => s.id), ['a', 'b']);
  });

  test('elimina toglie la spesa', () async {
    await controller.carica();

    await controller.elimina(controller.spese.last);

    expect(controller.spese.map((s) => s.id), ['a']);
    expect(repo.eliminaChiamate, 1);
  });

  test('le scritture avvisano chi ascolta', () async {
    await controller.carica();
    var avvisi = 0;
    controller.addListener(() => avvisi++);

    await controller.elimina(controller.spese.last);

    expect(avvisi, greaterThan(0));
  });
}
