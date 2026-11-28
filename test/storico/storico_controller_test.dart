import 'package:casa/core/app_exception.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/storico/storico_controller.dart';
import 'package:casa/storico/voce_storico.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import 'filtra_storico_test.dart' show fatta;

void main() {
  late FakeSpeseRepository spese;
  late FakeAttivitaRepository attivita;
  late StoricoController controller;

  setUp(() {
    spese = FakeSpeseRepository(
      spese: [
        Spesa(
          id: 's1',
          titolo: 'Idraulico',
          importo: 120,
          categoria: CategoriaSpesa.manutenzione,
          scadenza: DateTime(2026, 11, 5),
          pagataIl: DateTime(2026, 11, 6),
        ),
        Spesa(
          id: 's2',
          titolo: 'Affitto',
          importo: 850,
          categoria: CategoriaSpesa.affitto,
          scadenza: DateTime(2026, 12, 1),
        ),
      ],
    );
    attivita = FakeAttivitaRepository([
      fatta('a1', 'Rubinetto', DateTime(2026, 11, 7)),
      attivitaDiProva('a2', 'Ancora da fare'),
    ]);
    controller = StoricoController(
      spese: spese,
      attivita: attivita,
      oggi: () => DateTime(2026, 11, 28),
    );
  });

  test('unisce spese pagate e attività fatte', () async {
    expect(controller.caricamento, isTrue);
    await controller.carica();
    expect(controller.caricamento, isFalse);
    expect(controller.vuoto, isFalse);
    expect(controller.risultati.map((v) => v.titolo), [
      'Rubinetto',
      'Idraulico',
    ]);
  });

  test('cambiaFiltri filtra senza rileggere', () async {
    await controller.carica();
    controller.cambiaFiltri(const FiltriStorico(tipi: {TipoVoce.spesa}));
    expect(controller.risultati.map((v) => v.titolo), ['Idraulico']);
  });

  test('un errore di lettura va in errore', () async {
    spese.erroreLettura = AppException.nessunaConnessione;
    await controller.carica();
    expect(controller.errore, 'Nessuna connessione');
    expect(controller.caricamento, isFalse);
  });

  test('niente pagate né fatte → vuoto', () async {
    spese.spese.removeAt(0);
    attivita.lista.removeAt(0);
    await controller.carica();
    expect(controller.vuoto, isTrue);
  });
}
