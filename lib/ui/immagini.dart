import 'package:flutter/material.dart';

/// Le illustrazioni PNG in `assets/icon/` (registrate nel `pubspec.yaml`).
abstract final class Immagini {
  static const fiamma = 'assets/icon/fire.png';
  static const luce = 'assets/icon/luce.png';
  static const acqua = 'assets/icon/water.png';
  static const wifi = 'assets/icon/Wi‑Fi.png';
  static const calendario = 'assets/icon/calenar.png';
  static const portafoglio = 'assets/icon/wallet.png';
  static const archivio = 'assets/icon/archive.png';
  static const persone = 'assets/icon/person.png';
  static const impostazioni = 'assets/icon/settings.png';
  static const diario = 'assets/icon/diary.png';
  static const casa = 'assets/icon/casa_house.png';
  static const condominio = 'assets/icon/condominio.png';
  static const manutenzione = 'assets/icon/manutenzion.png';
  static const altro = 'assets/icon/altro.png';
  static const ricevuta = 'assets/icon/receipe.png';
  static const conferma = 'assets/icon/confirm.png';
  static const cestino = 'assets/icon/cestino.png';
  static const aggiungi = 'assets/icon/icon_Add.png';
  static const lucchetto = 'assets/icon/lock.png';
  static const apple = 'assets/icon/apple_sign_in.png';
  static const google = 'assets/icon/google_sign_in.png';
  static const googleIos = 'assets/icon/google_sign_in_ios.png';
}

/// Un'illustrazione usata come icona: quadrata, decorativa (il significato
/// lo dà sempre il testo accanto) e decodificata già piccola, perché i file
/// originali sono larghi più di 1000 pixel.
class ImmagineIcona extends StatelessWidget {
  const ImmagineIcona(this.percorso, {super.key, this.dimensione = 24})
    : _ritaglia = false;

  /// Centra la sagoma 3D, senza contare i margini trasparenti del PNG.
  const ImmagineIcona.illustrata(
    this.percorso, {
    super.key,
    required this.dimensione,
  }) : _ritaglia = true;

  final String percorso;
  final double dimensione;
  final bool _ritaglia;

  // Limiti misurati sugli asset originali, con un piccolo margine per
  // l'antialiasing, normalizzati nel riquadro quadrato con BoxFit.contain.
  // Per i PNG non quadrati si include anche il letterboxing verticale.
  static const _sagome = {
    Immagini.casa: Rect.fromLTRB(
      164 / 1312,
      (126 + (1312 - 1199) / 2) / 1312,
      1146 / 1312,
      (1049 + (1312 - 1199) / 2) / 1312,
    ),
    Immagini.archivio: Rect.fromLTRB(
      189 / 1254,
      257 / 1254,
      1068 / 1254,
      1018 / 1254,
    ),
    Immagini.persone: Rect.fromLTRB(
      48 / 1470,
      (19 + (1470 - 1070) / 2) / 1470,
      1428 / 1470,
      (1070 + (1470 - 1070) / 2) / 1470,
    ),
    Immagini.impostazioni: Rect.fromLTRB(
      108 / 1254,
      151 / 1254,
      1136 / 1254,
      1153 / 1254,
    ),
    Immagini.calendario: Rect.fromLTRB(
      167 / 1254,
      138 / 1254,
      1059 / 1254,
      1085 / 1254,
    ),
    Immagini.portafoglio: Rect.fromLTRB(
      192 / 1312,
      (128 + (1312 - 1199) / 2) / 1312,
      1161 / 1312,
      (1074 + (1312 - 1199) / 2) / 1312,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final pixel = (dimensione * MediaQuery.devicePixelRatioOf(context)).ceil();
    final immagine = SizedBox.square(
      dimension: dimensione,
      child: Image.asset(
        percorso,
        fit: BoxFit.contain,
        cacheWidth: pixel,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    );
    final sagoma = _ritaglia ? _sagome[percorso] : null;
    if (sagoma == null) return immagine;
    // La sagoma è misurata sul quadrato originale: i vincoli della card
    // devono ridurre l'intera sagoma, senza deformare quel quadrato prima
    // del ritaglio dei soli margini trasparenti.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: ClipRect(
        child: Align(
          widthFactor: sagoma.width,
          heightFactor: sagoma.height,
          alignment: Alignment(
            2 * sagoma.left / (1 - sagoma.width) - 1,
            2 * sagoma.top / (1 - sagoma.height) - 1,
          ),
          child: immagine,
        ),
      ),
    );
  }
}
