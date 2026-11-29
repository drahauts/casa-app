import 'package:casa/core/categoria_spesa.dart';
import 'package:casa/core/scadenze.dart';
import 'package:casa/spese/calcoli.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/ui/formati.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final oggi = DateTime(2026, 12, 28, 19);
  Spesa spesa(String id, DateTime data, {bool pagata = false}) => Spesa(
    id: id,
    titolo: id,
    importo: .1,
    categoria: CategoriaSpesa.altro,
    scadenza: data,
    pagataIl: pagata ? oggi : null,
  );

  test(
    'include arretrate e tutto il settimo giorno, deduplica ed esclude pagate',
    () {
      final prima = spesa('arretrata', DateTime(2025));
      final lista = scadenzeEntroSetteGiorni([
        spesa('ottavo', DateTime(2027, 1, 5)),
        spesa('settimo', DateTime(2027, 1, 4, 23, 59)),
        prima,
        prima,
        spesa('pagata', DateTime(2026, 12, 28), pagata: true),
      ], oggi);
      expect(lista.map((s) => s.id), ['arretrata', 'settimo']);
      expect(lista.fold<int>(0, (n, s) => n + s.centesimi), 20);
      expect(scadenzeEntroSetteGiorni([], oggi), isEmpty);
      final riepilogo = RiepilogoScadenze(lista, oggi);
      expect(riepilogo.centesimi, 20);
      expect(
        riepilogo.prossimaPerCategoria(CategoriaSpesa.altro),
        DateTime(2025),
      );
      expect(riepilogo.prossimaPerCategoria(CategoriaSpesa.affitto), isNull);
    },
  );

  test('giorni di calendario e testi relativi anche al cambio anno', () {
    expect(formattaScadenza(oggi, oggi), 'Oggi');
    expect(formattaScadenza(oggi, oggi, pagamento: true), 'Scade oggi');
    expect(formattaScadenza(DateTime(2026, 12, 29), oggi), 'Domani');
    expect(formattaScadenza(DateTime(2027, 1, 1), oggi), 'Tra 4 giorni');
    expect(
      formattaScadenza(DateTime(2026, 12, 27), oggi),
      'Scaduta da 1 giorno',
    );
    expect(
      giorniAllaScadenza(DateTime(2026, 3, 30), DateTime(2026, 3, 28, 23)),
      2,
    );
  });
}
