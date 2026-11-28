/// Un'attività della casa (tabella `tasks`).
class Attivita {
  const Attivita({
    required this.id,
    required this.titolo,
    this.descrizione,
    this.scadenza,
    this.fattaIl,
    this.fattaDa,
    required this.creataIl,
  });

  factory Attivita.fromJson(Map<String, dynamic> json) {
    final scadenza = json['scadenza'] as String?;
    final fattaIl = json['fatta_il'] as String?;
    return Attivita(
      id: json['id'] as String,
      titolo: json['titolo'] as String,
      descrizione: json['descrizione'] as String?,
      scadenza: scadenza == null ? null : DateTime.parse(scadenza),
      fattaIl: fattaIl == null ? null : DateTime.parse(fattaIl).toLocal(),
      fattaDa: json['fatta_da'] as String?,
      creataIl: DateTime.parse(json['creata_il'] as String).toLocal(),
    );
  }

  final String id;
  final String titolo;
  final String? descrizione;

  /// Una data senza ora: viene interpretata nell'ora locale.
  final DateTime? scadenza;
  final DateTime? fattaIl;
  final String? fattaDa;
  final DateTime creataIl;

  bool get fatta => fattaIl != null;
}
