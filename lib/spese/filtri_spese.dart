import 'spesa.dart';
import '../core/categoria_spesa.dart';
import 'calcoli.dart';

enum StatoFiltro { tutte, daPagare, pagate, scadute }

enum OrdineSpese {
  scadenzaCrescente,
  scadenzaDecrescente,
  importoCrescente,
  importoDecrescente,
}

class FiltriSpese {
  String testo = '';
  StatoFiltro stato = StatoFiltro.tutte;
  Set<CategoriaSpesa> categorie = {};
  DateTime? dal;
  DateTime? al;
  int? minimo;
  int? massimo;
  bool prossime = false;
  OrdineSpese ordine = OrdineSpese.scadenzaCrescente;

  bool get avanzati =>
      categorie.isNotEmpty ||
      dal != null ||
      al != null ||
      minimo != null ||
      massimo != null ||
      ordine != OrdineSpese.scadenzaCrescente;
  FiltriSpese copia() => FiltriSpese()
    ..testo = testo
    ..stato = stato
    ..categorie = {...categorie}
    ..dal = dal
    ..al = al
    ..minimo = minimo
    ..massimo = massimo
    ..prossime = prossime
    ..ordine = ordine;

  List<Spesa> applica(
    List<Spesa> originali,
    DateTime oggi, {
    CategoriaSpesa? categoria,
  }) {
    final base = prossime
        ? scadenzeEntroSetteGiorni(originali, oggi)
        : originali;
    final risultato = base
        .where(
          (s) =>
              s.titolo.toLowerCase().contains(testo.trim().toLowerCase()) &&
              (categoria == null || s.categoria == categoria) &&
              (categorie.isEmpty || categorie.contains(s.categoria)) &&
              (dal == null || !s.scadenza.isBefore(dal!)) &&
              (al == null ||
                  s.scadenza.isBefore(
                    DateTime(al!.year, al!.month, al!.day + 1),
                  )) &&
              (minimo == null || s.centesimi >= minimo!) &&
              (massimo == null || s.centesimi <= massimo!) &&
              switch (stato) {
                StatoFiltro.tutte => true,
                StatoFiltro.daPagare => !s.pagata && !s.scadutaIl(oggi),
                StatoFiltro.pagate => s.pagata,
                StatoFiltro.scadute => s.scadutaIl(oggi),
              },
        )
        .toList();
    risultato.sort((a, b) {
      final confronto = switch (ordine) {
        OrdineSpese.scadenzaCrescente => a.scadenza.compareTo(b.scadenza),
        OrdineSpese.scadenzaDecrescente => b.scadenza.compareTo(a.scadenza),
        OrdineSpese.importoCrescente => a.centesimi.compareTo(b.centesimi),
        OrdineSpese.importoDecrescente => b.centesimi.compareTo(a.centesimi),
      };
      return confronto == 0 ? a.titolo.compareTo(b.titolo) : confronto;
    });
    return risultato;
  }
}
