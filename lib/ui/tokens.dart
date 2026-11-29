import 'package:flutter/widgets.dart';

/// Gli spazi del kit: una scala a passi di 4 (spec §7.4).
abstract final class Spazi {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

/// I raggi degli angoli (spec §7.5).
abstract final class Raggi {
  /// Quadratino dell'icona.
  static const piccolo = 10.0;

  /// Righe e campi di testo.
  static const medio = 16.0;

  /// Riquadri delle categorie.
  static const grande = 20.0;

  /// Card del totale, barra, fogli dal basso.
  static const extra = 24.0;

  /// Casella delle attività.
  static const casella = 7.0;

  /// Chip e badge.
  static const pillola = 999.0;
}

/// Le misure fisse dei componenti (spec §7–§9).
abstract final class Misure {
  /// Area minima da toccare (spec §9).
  static const areaMinima = 48.0;

  /// I pulsanti rotondi di vetro (Impostazioni, Indietro).
  static const cerchio = 40.0;
  static const altezzaPulsante = 52.0;
  static const altezzaBarra = 62.0;
  static const marginBarra = 12.0;
  static const pulsantePiu = 52.0;
  static const trattinoLarghezza = 22.0;
  static const trattinoAltezza = 3.0;
  static const avatarPiccolo = 36.0;
  static const avatarGrande = 72.0;
  static const quadratino = 40.0;
  static const anteprimaAllegato = 72.0;
  static const illustrazioneAutenticazione = 180.0;
  static const pulsanteSocial = 56.0;
  static const opacitaDisabilitato = 0.4;

  /// Sul web l'app resta larga come un telefono (spec §4).
  static const larghezzaMassima = 480.0;

  /// Il testo del telefono si ingrandisce fino a 1,5× (spec §9).
  static const scalaMassimaTesto = 1.5;

  /// Da 1,3× il bento passa a una colonna (spec §9).
  static const scalaUnaColonna = 1.3;

  /// La sfocatura della barra di navigazione (spec §7.6).
  static const sigmaBarra = 12.0;
}

/// Durate e curva delle animazioni (spec §7.8).
abstract final class Movimento {
  static const breve = Duration(milliseconds: 150);
  static const media = Duration(milliseconds: 250);
  static const curva = Curves.easeOutCubic;

  /// [durata], oppure zero se il telefono chiede di ridurre il movimento.
  static Duration durata(BuildContext context, Duration durata) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : durata;
}
