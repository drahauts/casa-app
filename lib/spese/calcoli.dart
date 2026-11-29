/// I conti per la Dashboard e la schermata Spese. Sono funzioni "pure":
/// ricevono la lista e la data di oggi e restituiscono un risultato, senza
/// leggere niente da fuori. Così si provano facilmente nei test.
///
/// Tutte ignorano le spese già pagate, e le somme si fanno in centesimi.
library;

import '../core/categoria_spesa.dart';
import '../core/scadenze.dart';
import 'spesa.dart';

/// Tutte le scadenze rilevanti, senza duplicati e senza limite di righe.
List<Spesa> scadenzeEntroSetteGiorni(List<Spesa> spese, DateTime oggi) {
  final viste = <String>{};
  return _ordinate(spese)
      .where(
        (s) => giorniAllaScadenza(s.scadenza, oggi) <= 7 && viste.add(s.id),
      )
      .toList();
}

/// Un'unica selezione alimenta sia il riepilogo sia le date delle categorie.
class RiepilogoScadenze {
  RiepilogoScadenze(List<Spesa> spese, DateTime oggi)
    : pagamenti = List.unmodifiable(scadenzeEntroSetteGiorni(spese, oggi));

  final List<Spesa> pagamenti;
  int get centesimi => pagamenti.fold(0, (somma, s) => somma + s.centesimi);
  num get totale => centesimi / 100;
  bool get stimato => pagamenti.any((s) => s.importoStimato);

  DateTime? prossimaPerCategoria(CategoriaSpesa categoria) {
    for (final s in pagamenti) {
      if (s.categoria == categoria) return s.scadenza;
    }
    return null;
  }
}

/// Il totale "Da pagare a {mese}" (spec §7.4).
class RiepilogoMese {
  const RiepilogoMese({
    required this.centesimi,
    required this.stimato,
    required this.spese,
    required this.scadute,
    required this.stimate,
  });

  final int centesimi;

  /// Almeno un importo è stimato: il totale si mostra con "~".
  final bool stimato;
  final int spese;
  final int scadute;
  final int stimate;

  num get totale => centesimi / 100;
}

/// Un riquadro della Dashboard: una categoria con le sue spese del mese.
class RiepilogoCategoria {
  const RiepilogoCategoria({
    required this.categoria,
    required this.centesimi,
    required this.spese,
    required this.stimata,
    required this.scaduta,
    required this.primaScadenza,
  });

  final CategoriaSpesa categoria;
  final int centesimi;
  final int spese;
  final bool stimata;
  final bool scaduta;
  final DateTime primaScadenza;

  num get totale => centesimi / 100;
}

/// Le spese da pagare entro l'ultimo giorno del mese di [oggi], comprese
/// quelle già scadute, ordinate.
List<Spesa> _delMese(List<Spesa> spese, DateTime oggi) {
  final fineMese = DateTime(oggi.year, oggi.month + 1, 0);
  return _ordinate(spese).where((s) => !s.scadenza.isAfter(fineMese)).toList();
}

/// Le spese non pagate, dalla scadenza più vicina; a parità di data per
/// titolo, così la lista non "salta" quando si ricarica.
List<Spesa> _ordinate(List<Spesa> spese) {
  return spese.where((s) => !s.pagata).toList()..sort((a, b) {
    final perData = a.scadenza.compareTo(b.scadenza);
    return perData != 0 ? perData : a.titolo.compareTo(b.titolo);
  });
}

RiepilogoMese riepilogoMese(List<Spesa> spese, DateTime oggi) {
  final delMese = _delMese(spese, oggi);
  return RiepilogoMese(
    centesimi: delMese.fold(0, (somma, s) => somma + s.centesimi),
    stimato: delMese.any((s) => s.importoStimato),
    spese: delMese.length,
    scadute: delMese.where((s) => s.scadutaIl(oggi)).length,
    stimate: delMese.where((s) => s.importoStimato).length,
  );
}

/// Solo le categorie con spese entro fine mese, ordinate per la scadenza
/// più vicina (spec del kit §8.2).
List<RiepilogoCategoria> riquadriDelMese(List<Spesa> spese, DateTime oggi) {
  return [
    // perCategoria tiene già l'ordine per la scadenza più vicina.
    for (final (categoria, gruppo) in perCategoria(_delMese(spese, oggi)))
      RiepilogoCategoria(
        categoria: categoria,
        centesimi: gruppo.fold(0, (somma, s) => somma + s.centesimi),
        spese: gruppo.length,
        stimata: gruppo.any((s) => s.importoStimato),
        scaduta: gruppo.any((s) => s.scadutaIl(oggi)),
        primaScadenza: gruppo.first.scadenza,
      ),
  ];
}

/// Al massimo [quante] spese: prima le scadute, poi per scadenza (le
/// scadute hanno comunque le date più vecchie).
List<Spesa> inScadenza(List<Spesa> spese, {int quante = 3}) =>
    _ordinate(spese).take(quante).toList();

/// I gruppi per mese della schermata Spese: il mese è il primo giorno.
List<(DateTime, List<Spesa>)> perMese(List<Spesa> spese) {
  final gruppi = <DateTime, List<Spesa>>{};
  for (final s in _ordinate(spese)) {
    final mese = DateTime(s.scadenza.year, s.scadenza.month);
    (gruppi[mese] ??= []).add(s);
  }
  // Le spese sono già in ordine: anche i mesi lo sono.
  return [for (final e in gruppi.entries) (e.key, e.value)];
}

/// I gruppi per categoria, dalla categoria con la scadenza più vicina.
List<(CategoriaSpesa, List<Spesa>)> perCategoria(List<Spesa> spese) {
  final gruppi = <CategoriaSpesa, List<Spesa>>{};
  for (final s in _ordinate(spese)) {
    (gruppi[s.categoria] ??= []).add(s);
  }
  return [for (final e in gruppi.entries) (e.key, e.value)];
}
