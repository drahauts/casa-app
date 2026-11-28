/// Metadati di un allegato salvato (tabella `attachments`).
class Allegato {
  const Allegato({
    required this.id,
    required this.path,
    required this.nomeFile,
    required this.tipoMime,
    required this.dimensione,
    required this.caricatoIl,
  });

  factory Allegato.fromJson(Map<String, dynamic> json) => Allegato(
    id: json['id'] as String,
    path: json['path'] as String,
    nomeFile: json['nome_file'] as String,
    tipoMime: json['tipo_mime'] as String,
    dimensione: json['dimensione'] as int,
    caricatoIl: DateTime.parse(json['caricato_il'] as String).toLocal(),
  );

  final String id;
  final String path;
  final String nomeFile;
  final String tipoMime;
  final int dimensione;
  final DateTime caricatoIl;

  bool get pdf => tipoMime == 'application/pdf';
}

enum TipoProprietario {
  spesa('spesa_id'),
  attivita('attivita_id');

  const TipoProprietario(this.colonna);
  final String colonna;
}
