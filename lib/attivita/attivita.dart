enum PrioritaAttivita {
  bassa('Bassa'),
  media('Media'),
  alta('Alta');

  const PrioritaAttivita(this.etichetta);

  final String etichetta;
}

/// Dopo una consegna privata, il mittente riceve solo l'id del salvataggio.
typedef SalvataggioAttivita = ({String id, Attivita? visibile});

/// Un'attività della casa (tabella `tasks`).
class Attivita {
  const Attivita({
    required this.id,
    required this.titolo,
    this.descrizione,
    this.scadenza,
    this.assegnataA,
    this.soloAssegnatario = false,
    this.priorita,
    this.inizioMinuti,
    this.fineMinuti,
    this.fattaIl,
    this.fattaDa,
    this.creataDa,
    required this.creataIl,
  });

  factory Attivita.fromJson(Map<String, dynamic> json) {
    final scadenza = json['scadenza'] as String?;
    final fattaIl = json['fatta_il'] as String?;
    final priorita = json['priorita'] as String?;
    return Attivita(
      id: json['id'] as String,
      titolo: json['titolo'] as String,
      descrizione: json['descrizione'] as String?,
      scadenza: scadenza == null ? null : DateTime.parse(scadenza),
      assegnataA: json['assegnata_a'] as String?,
      soloAssegnatario: json['solo_assegnatario'] as bool? ?? false,
      priorita: priorita == null
          ? null
          : PrioritaAttivita.values.byName(priorita),
      inizioMinuti: json['inizio_minuti'] as int?,
      fineMinuti: json['fine_minuti'] as int?,
      fattaIl: fattaIl == null ? null : DateTime.parse(fattaIl).toLocal(),
      fattaDa: json['fatta_da'] as String?,
      creataDa: json['creata_da'] as String?,
      creataIl: DateTime.parse(json['creata_il'] as String).toLocal(),
    );
  }

  final String id;
  final String titolo;
  final String? descrizione;

  /// Una data senza ora: viene interpretata nell'ora locale.
  final DateTime? scadenza;
  final String? assegnataA;
  final bool soloAssegnatario;
  final PrioritaAttivita? priorita;

  /// Minuti dalla mezzanotte, riferiti al giorno della scadenza.
  final int? inizioMinuti;
  final int? fineMinuti;
  final DateTime? fattaIl;
  final String? fattaDa;

  /// Chi l'ha creata: un'attività riservata la vedono lui e l'assegnatario.
  final String? creataDa;
  final DateTime creataIl;

  bool get fatta => fattaIl != null;
}
