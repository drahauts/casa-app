import 'package:casa/core/categoria_spesa.dart';
import 'package:casa/spese/spesa.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Spesa.fromJson', () {
    test('legge una riga completa', () {
      final s = Spesa.fromJson({
        'id': 's1',
        'home_id': 'h1',
        'titolo': 'Bolletta luce',
        'importo': 84.5,
        'categoria': 'luce',
        'scadenza': '2026-12-01',
        'importo_variabile': true,
        'importo_stimato': true,
        'note': 'Contatore 2',
        'pagata_il': '2026-11-03T09:00:00Z',
        'pagata_da': 'u2',
        'creata_da': 'u1',
        'creata_il': '2026-11-01T10:00:00Z',
      });

      expect(s.id, 's1');
      expect(s.titolo, 'Bolletta luce');
      expect(s.importo, 84.5);
      expect(s.categoria, CategoriaSpesa.luce);
      expect(s.scadenza, DateTime(2026, 12, 1));
      expect(s.importoVariabile, isTrue);
      expect(s.importoStimato, isTrue);
      expect(s.note, 'Contatore 2');
      expect(s.pagataIl, DateTime.utc(2026, 11, 3, 9).toLocal());
      expect(s.pagataDa, 'u2');
      expect(s.pagata, isTrue);
    });

    test('importo intero e campi facoltativi assenti', () {
      final s = Spesa.fromJson({
        'id': 's2',
        'titolo': 'Affitto',
        'importo': 850,
        'categoria': 'affitto',
        'scadenza': '2026-11-01',
        'importo_variabile': false,
        'importo_stimato': false,
        'note': null,
        'pagata_il': null,
        'pagata_da': null,
      });

      expect(s.importo, 850);
      expect(s.note, isNull);
      expect(s.pagata, isFalse);
    });
  });

  group('scadutaIl', () {
    Spesa conScadenza(DateTime scadenza, {DateTime? pagataIl}) => Spesa(
      id: 's',
      titolo: 'x',
      importo: 1,
      categoria: CategoriaSpesa.altro,
      scadenza: scadenza,
      pagataIl: pagataIl,
    );

    test('scaduta ieri → true anche appena dopo mezzanotte', () {
      expect(
        conScadenza(DateTime(2026, 11, 25))
            .scadutaIl(DateTime(2026, 11, 26, 0, 1)),
        isTrue,
      );
    });

    test('scade oggi → false anche a fine giornata', () {
      expect(
        conScadenza(DateTime(2026, 11, 26))
            .scadutaIl(DateTime(2026, 11, 26, 23, 59)),
        isFalse,
      );
    });

    test('pagata → mai scaduta', () {
      expect(
        conScadenza(
          DateTime(2026, 10, 1),
          pagataIl: DateTime(2026, 10, 2),
        ).scadutaIl(DateTime(2026, 11, 26)),
        isFalse,
      );
    });
  });

  test('centesimi senza errori di arrotondamento', () {
    Spesa con(num importo) => Spesa(
      id: 's',
      titolo: 'x',
      importo: importo,
      categoria: CategoriaSpesa.altro,
      scadenza: DateTime(2026, 1, 1),
    );
    expect(con(0.1).centesimi, 10);
    expect(con(1083.9).centesimi, 108390);
    expect(con(850).centesimi, 85000);
  });

  group('BozzaSpesa', () {
    test('toJson: data yyyy-MM-dd, testi senza spazi, note vuote → null', () {
      final json = BozzaSpesa(
        titolo: '  Luce ',
        importo: 84.5,
        categoria: CategoriaSpesa.luce,
        scadenza: DateTime(2026, 2, 3),
        importoVariabile: true,
        note: '  ',
      ).toJson();

      expect(json, {
        'titolo': 'Luce',
        'importo': 84.5,
        'categoria': 'luce',
        'scadenza': '2026-02-03',
        'importo_variabile': true,
        'note': null,
        'attivita_id': null,
      });
    });

    test('BozzaSpesa.da copia i campi della spesa', () {
      final spesa = Spesa(
        id: 's1',
        titolo: 'Gas',
        importo: 40,
        categoria: CategoriaSpesa.gas,
        scadenza: DateTime(2026, 12, 5),
        importoVariabile: true,
        note: 'Acconto',
      );
      final bozza = BozzaSpesa.da(spesa);

      expect(bozza.titolo, 'Gas');
      expect(bozza.importo, 40);
      expect(bozza.categoria, CategoriaSpesa.gas);
      expect(bozza.scadenza, DateTime(2026, 12, 5));
      expect(bozza.importoVariabile, isTrue);
      expect(bozza.note, 'Acconto');
    });
  });

  group("collegamento con un'attività", () {
    test('fromJson legge attivita_id', () {
      final s = Spesa.fromJson({
        'id': 's1',
        'titolo': 'Idraulico',
        'importo': 120,
        'categoria': 'manutenzione',
        'scadenza': '2026-12-05',
        'attivita_id': 't1',
      });
      expect(s.attivitaId, 't1');
    });

    test('la bozza lo scrive e BozzaSpesa.da lo copia', () {
      final bozza = BozzaSpesa(
        titolo: 'Idraulico',
        importo: 120,
        categoria: CategoriaSpesa.manutenzione,
        scadenza: DateTime(2026, 12, 5),
        attivitaId: 't1',
      );
      expect(bozza.toJson()['attivita_id'], 't1');
      final copia = BozzaSpesa.da(
        Spesa(
          id: 's1',
          titolo: 'Idraulico',
          importo: 120,
          categoria: CategoriaSpesa.manutenzione,
          scadenza: DateTime(2026, 12, 5),
          attivitaId: 't1',
        ),
      );
      expect(copia.attivitaId, 't1');
      // Senza collegamento si scrive null: così "Togli" lo cancella davvero.
      final senza = BozzaSpesa(
        titolo: 'X',
        importo: 1,
        categoria: CategoriaSpesa.altro,
        scadenza: DateTime(2026, 12, 5),
      ).toJson();
      expect(senza.containsKey('attivita_id'), isTrue);
      expect(senza['attivita_id'], isNull);
    });
  });
}
