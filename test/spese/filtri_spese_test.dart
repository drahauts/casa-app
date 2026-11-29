import 'package:casa/spese/filtri_spese.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/core/categoria_spesa.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final oggi = DateTime(2026, 11, 29);
  Spesa spesa(String id, int giorno, {bool pagata = false, num importo = 10}) =>
      Spesa(
        id: id,
        titolo: 'Luce $id',
        importo: importo,
        categoria: CategoriaSpesa.luce,
        scadenza: DateTime(2026, 11, giorno),
        pagataIl: pagata ? oggi : null,
      );
  final dati = [
    spesa('scaduta', 28),
    spesa('oggi', 29),
    spesa('pagata', 28, pagata: true),
    spesa('sette', 36),
    spesa('otto', 37),
  ];
  test('stati distinguono scadute, oggi e pagate', () {
    final f = FiltriSpese()..stato = StatoFiltro.scadute;
    expect(f.applica(dati, oggi).map((s) => s.id), ['scaduta']);
    f.stato = StatoFiltro.pagate;
    expect(f.applica(dati, oggi).single.id, 'pagata');
    f.stato = StatoFiltro.daPagare;
    expect(f.applica(dati, oggi).length, 3);
  });
  test(
    'dashboard include scadute e settimo giorno, esclude pagate e ottavo',
    () {
      final f = FiltriSpese()..prossime = true;
      expect(f.applica(dati, oggi).map((s) => s.id), [
        'scaduta',
        'oggi',
        'sette',
      ]);
    },
  );
  test(
    'ricerca, periodo, importi e categorie si combinano senza mutare dati',
    () {
      final f = FiltriSpese()
        ..testo = ' OGGI '
        ..dal = oggi
        ..al = oggi
        ..minimo = 1000
        ..massimo = 1000
        ..categorie = {CategoriaSpesa.luce};
      expect(f.applica(dati, oggi).single.id, 'oggi');
      f.categorie = {CategoriaSpesa.gas};
      expect(f.applica(dati, oggi), isEmpty);
      expect(dati.length, 5);
    },
  );
  test('ordinamento importi e copia indipendente', () {
    final f = FiltriSpese()..ordine = OrdineSpese.importoDecrescente;
    expect(
      f.applica([spesa('a', 29), spesa('b', 29, importo: 20)], oggi).first.id,
      'b',
    );
    final copia = f.copia()..categorie.add(CategoriaSpesa.gas);
    expect(f.categorie, isEmpty);
    expect(copia.categorie, isNotEmpty);
  });
}
