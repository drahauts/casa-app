import '../core/categoria_spesa.dart';

/// Una spesa di casa (tabella `expenses`).
class Spesa {
  const Spesa({
    required this.id,
    required this.titolo,
    required this.importo,
    required this.categoria,
    required this.scadenza,
    this.importoVariabile = false,
    this.importoStimato = false,
    this.note,
    this.pagataIl,
    this.pagataDa,
    this.attivitaId,
  });

  factory Spesa.fromJson(Map<String, dynamic> json) {
    final pagataIl = json['pagata_il'] as String?;
    return Spesa(
      id: json['id'] as String,
      titolo: json['titolo'] as String,
      importo: json['importo'] as num,
      categoria: CategoriaSpesa.values.byName(json['categoria'] as String),
      // "2026-12-01" senza ora: DateTime.parse dà la mezzanotte locale.
      scadenza: DateTime.parse(json['scadenza'] as String),
      importoVariabile: json['importo_variabile'] as bool? ?? false,
      importoStimato: json['importo_stimato'] as bool? ?? false,
      note: json['note'] as String?,
      pagataIl: pagataIl == null ? null : DateTime.parse(pagataIl).toLocal(),
      pagataDa: json['pagata_da'] as String?,
      attivitaId: json['attivita_id'] as String?,
    );
  }

  final String id;
  final String titolo;

  /// In euro, con al massimo 2 decimali.
  final num importo;
  final CategoriaSpesa categoria;

  /// Solo il giorno (a mezzanotte, ora locale).
  final DateTime scadenza;

  /// Cambia ogni volta (per esempio la luce).
  final bool importoVariabile;

  /// L'importo è stato copiato da una spesa precedente e non è ancora quello
  /// vero: si mostra con "~".
  final bool importoStimato;
  final String? note;
  final DateTime? pagataIl;

  /// L'id dell'utente che ha pagato.
  final String? pagataDa;

  /// L'attività da cui nasce la spesa (spec §7.3), se c'è.
  final String? attivitaId;

  bool get pagata => pagataIl != null;

  /// Scaduta = non pagata e con la scadenza **prima** di oggi: il giorno
  /// della scadenza non è ancora scaduta.
  bool scadutaIl(DateTime oggi) =>
      !pagata && scadenza.isBefore(DateTime(oggi.year, oggi.month, oggi.day));

  /// L'importo in centesimi interi: le somme si fanno così, senza gli errori
  /// di arrotondamento dei numeri con la virgola (0,10 + 0,20 = 0,30).
  int get centesimi => (importo * 100).round();
}

/// Quello che l'utente scrive nel modulo "Aggiungi / Modifica spesa".
class BozzaSpesa {
  const BozzaSpesa({
    required this.titolo,
    required this.importo,
    required this.categoria,
    required this.scadenza,
    this.importoVariabile = false,
    this.note,
    this.attivitaId,
  });

  factory BozzaSpesa.da(Spesa spesa) => BozzaSpesa(
    titolo: spesa.titolo,
    importo: spesa.importo,
    categoria: spesa.categoria,
    scadenza: spesa.scadenza,
    importoVariabile: spesa.importoVariabile,
    note: spesa.note,
    attivitaId: spesa.attivitaId,
  );

  final String titolo;
  final num importo;
  final CategoriaSpesa categoria;
  final DateTime scadenza;
  final bool importoVariabile;
  final String? note;
  final String? attivitaId;

  /// Le colonne da scrivere in `expenses` (senza casa e senza "stimato").
  Map<String, dynamic> toJson() {
    final note = this.note?.trim();
    return {
      'titolo': titolo.trim(),
      'importo': importo,
      'categoria': categoria.name,
      'scadenza': _data(scadenza),
      'importo_variabile': importoVariabile,
      'note': note == null || note.isEmpty ? null : note,
      // Sempre presente: null toglie il collegamento.
      'attivita_id': attivitaId,
    };
  }
}

/// "2026-02-03": il formato delle colonne `date` di Postgres.
String _data(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
