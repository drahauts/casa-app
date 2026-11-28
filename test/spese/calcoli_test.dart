import 'package:casa/core/categoria_spesa.dart';
import 'package:casa/spese/calcoli.dart';
import 'package:casa/spese/spesa.dart';
import 'package:flutter_test/flutter_test.dart';

var _n = 0;

Spesa _spesa(
  DateTime scadenza, {
  num importo = 10,
  CategoriaSpesa categoria = CategoriaSpesa.altro,
  bool stimata = false,
  bool pagata = false,
  String? titolo,
}) {
  _n++;
  return Spesa(
    id: 's$_n',
    titolo: titolo ?? 'Spesa $_n',
    importo: importo,
    categoria: categoria,
    scadenza: scadenza,
    importoStimato: stimata,
    pagataIl: pagata ? DateTime(2026, 11, 1) : null,
  );
}

void main() {
  final oggi = DateTime(2026, 11, 26, 18, 30);

  group('riepilogoMese', () {
    test('lista vuota → zero', () {
      final r = riepilogoMese([], oggi);
      expect(r.centesimi, 0);
      expect(r.totale, 0);
      expect(r.spese, 0);
      expect(r.scadute, 0);
      expect(r.stimato, isFalse);
    });

    test('conta le scadute e quelle entro fine mese, non il mese dopo', () {
      final r = riepilogoMese([
        _spesa(DateTime(2026, 10, 25), importo: 100),
        _spesa(DateTime(2026, 11, 30), importo: 20),
        _spesa(DateTime(2026, 12, 1), importo: 999),
      ], oggi);
      expect(r.centesimi, 12000);
      expect(r.totale, 120);
      expect(r.spese, 2);
      expect(r.scadute, 1);
    });

    test('31 dicembre: entra il 31/12, non l\'1/1 dell\'anno dopo', () {
      final r = riepilogoMese([
        _spesa(DateTime(2026, 12, 31), importo: 5),
        _spesa(DateTime(2027, 1, 1), importo: 7),
      ], DateTime(2026, 12, 31, 23));
      expect(r.centesimi, 500);
      expect(r.spese, 1);
    });

    test('una stimata → totale stimato', () {
      final r = riepilogoMese([
        _spesa(DateTime(2026, 11, 28), stimata: true),
        _spesa(DateTime(2026, 11, 29)),
      ], oggi);
      expect(r.stimato, isTrue);
      expect(r.stimate, 1);
    });

    test('0,10 + 0,20 = 0,30 esatti', () {
      final r = riepilogoMese([
        _spesa(DateTime(2026, 11, 27), importo: 0.1),
        _spesa(DateTime(2026, 11, 28), importo: 0.2),
      ], oggi);
      expect(r.centesimi, 30);
      expect(r.totale, 0.3);
    });

    test('le pagate non contano', () {
      final r = riepilogoMese([
        _spesa(DateTime(2026, 11, 20), pagata: true),
      ], oggi);
      expect(r.spese, 0);
      expect(r.scadute, 0);
    });
  });

  group('riquadriDelMese', () {
    test('solo categorie entro fine mese, per scadenza più vicina', () {
      final r = riquadriDelMese([
        _spesa(
          DateTime(2026, 11, 28),
          categoria: CategoriaSpesa.luce,
          importo: 84,
          stimata: true,
        ),
        _spesa(
          DateTime(2026, 11, 1),
          categoria: CategoriaSpesa.affitto,
          importo: 850,
        ),
        _spesa(DateTime(2026, 12, 5), categoria: CategoriaSpesa.gas),
      ], oggi);

      expect(r.map((c) => c.categoria), [
        CategoriaSpesa.affitto,
        CategoriaSpesa.luce,
      ]);
      expect(r[0].scaduta, isTrue);
      expect(r[0].totale, 850);
      expect(r[0].spese, 1);
      expect(r[0].primaScadenza, DateTime(2026, 11, 1));
      expect(r[1].scaduta, isFalse);
      expect(r[1].stimata, isTrue);
    });

    test('somma più spese della stessa categoria', () {
      final r = riquadriDelMese([
        _spesa(
          DateTime(2026, 11, 27),
          categoria: CategoriaSpesa.acqua,
          importo: 10.5,
        ),
        _spesa(
          DateTime(2026, 11, 29),
          categoria: CategoriaSpesa.acqua,
          importo: 4.25,
        ),
      ], oggi);
      expect(r.single.centesimi, 1475);
      expect(r.single.spese, 2);
    });
  });

  group('inScadenza', () {
    test('al massimo 3, prima la scaduta', () {
      final scaduta = _spesa(DateTime(2026, 11, 10));
      final r = inScadenza([
        _spesa(DateTime(2026, 12, 20)),
        _spesa(DateTime(2026, 11, 30)),
        scaduta,
        _spesa(DateTime(2027, 1, 5)),
        _spesa(DateTime(2026, 11, 28)),
      ]);
      expect(r, hasLength(3));
      expect(r.first, scaduta);
      expect(r.map((s) => s.scadenza), [
        DateTime(2026, 11, 10),
        DateTime(2026, 11, 28),
        DateTime(2026, 11, 30),
      ]);
    });

    test('ignora le pagate; a parità di data ordina per titolo', () {
      final r = inScadenza([
        _spesa(DateTime(2026, 11, 28), titolo: 'Zeta'),
        _spesa(DateTime(2026, 11, 1), pagata: true),
        _spesa(DateTime(2026, 11, 28), titolo: 'Alfa'),
      ]);
      expect(r.map((s) => s.titolo), ['Alfa', 'Zeta']);
    });
  });

  group('gruppi', () {
    test('perMese: novembre prima di gennaio, chiave = primo del mese', () {
      final g = perMese([
        _spesa(DateTime(2027, 1, 15)),
        _spesa(DateTime(2026, 11, 3)),
        _spesa(DateTime(2026, 11, 28)),
      ]);
      expect(g.map((e) => e.$1), [DateTime(2026, 11), DateTime(2027, 1)]);
      expect(g[0].$2.map((s) => s.scadenza), [
        DateTime(2026, 11, 3),
        DateTime(2026, 11, 28),
      ]);
    });

    test('perCategoria: per la scadenza più vicina della categoria', () {
      final g = perCategoria([
        _spesa(DateTime(2026, 11, 28), categoria: CategoriaSpesa.luce),
        _spesa(DateTime(2026, 12, 1), categoria: CategoriaSpesa.affitto),
        _spesa(DateTime(2026, 11, 2), categoria: CategoriaSpesa.affitto),
      ]);
      expect(g.map((e) => e.$1), [CategoriaSpesa.affitto, CategoriaSpesa.luce]);
      expect(g[0].$2, hasLength(2));
    });
  });
}
