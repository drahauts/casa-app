import 'dart:typed_data';

import '../core/app_exception.dart';

const dimensioneMassimaAllegato = 10 * 1024 * 1024;

/// Un'immagine o un PDF selezionato e pronto per il caricamento.
class FileScelto {
  const FileScelto({
    required this.byte,
    required this.nome,
    required this.tipoMime,
  });

  static FileScelto daFile({required Uint8List byte, required String nome}) {
    if (byte.length > dimensioneMassimaAllegato) {
      throw AppException.fileTroppoGrande;
    }
    final pulito = nome.trim();
    final punto = pulito.lastIndexOf('.');
    final originale = punto < 0
        ? ''
        : pulito.substring(punto + 1).toLowerCase();
    final (estensione, tipoMime) = switch (originale) {
      'jpg' || 'jpeg' => ('jpg', 'image/jpeg'),
      'png' => ('png', 'image/png'),
      'webp' => ('webp', 'image/webp'),
      'pdf' => ('pdf', 'application/pdf'),
      _ => throw AppException.formatoNonSupportato,
    };
    final base = punto < 0 ? pulito : pulito.substring(0, punto);
    final maxBase = 120 - estensione.length - 1;
    final nomeLimitato =
        '${base.substring(0, base.length.clamp(0, maxBase))}.$estensione';
    return FileScelto(byte: byte, nome: nomeLimitato, tipoMime: tipoMime);
  }

  final Uint8List byte;
  final String nome;
  final String tipoMime;

  String get estensione => nome.substring(nome.lastIndexOf('.') + 1);
}
