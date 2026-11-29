import 'package:flutter/material.dart';

/// Le illustrazioni PNG in `assets/` (registrate nel `pubspec.yaml`).
abstract final class Immagini {
  static const fiamma = 'assets/fire.png';
  static const luce = 'assets/luce.png';
  static const acqua = 'assets/water.png';
  static const wifi = 'assets/Wi‑Fi.png';
  static const calendario = 'assets/calenar.png';
  static const portafoglio = 'assets/wallet.png';
  static const casa = 'assets/casa_house.png';
  static const condominio = 'assets/condominio.png';
  static const manutenzione = 'assets/manutenzion.png';
  static const altro = 'assets/altro.png';
  static const ricevuta = 'assets/receipe.png';
  static const cestino = 'assets/cestino.png';
  static const aggiungi = 'assets/icon_Add.png';
  static const lucchetto = 'assets/lock.png';
  static const apple = 'assets/apple_sign_in.png';
  static const google = 'assets/google_sign_in.png';
  static const googleIos = 'assets/google_sign_in_ios.png';
}

/// Un'illustrazione usata come icona: quadrata, decorativa (il significato
/// lo dà sempre il testo accanto) e decodificata già piccola, perché i file
/// originali sono larghi più di 1000 pixel.
class ImmagineIcona extends StatelessWidget {
  const ImmagineIcona(this.percorso, {super.key, this.dimensione = 24});

  final String percorso;
  final double dimensione;

  @override
  Widget build(BuildContext context) {
    final pixel = (dimensione * MediaQuery.devicePixelRatioOf(context)).ceil();
    return SizedBox.square(
      dimension: dimensione,
      child: Image.asset(
        percorso,
        fit: BoxFit.contain,
        cacheWidth: pixel,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    );
  }
}
