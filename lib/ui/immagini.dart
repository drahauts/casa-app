import 'package:flutter/material.dart';

/// Le illustrazioni PNG in `assets/icon/` (registrate nel `pubspec.yaml`).
abstract final class Immagini {
  static const fiamma = 'assets/icon/fire.png';
  static const luce = 'assets/icon/luce.png';
  static const acqua = 'assets/icon/water.png';
  static const wifi = 'assets/icon/Wi‑Fi.png';
  static const calendario = 'assets/icon/calenar.png';
  static const portafoglio = 'assets/icon/wallet.png';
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
