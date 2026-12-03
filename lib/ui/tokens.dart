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
  static const illustrazioneStatoVuoto = 220.0;
  static const larghezzaAzioneStatoVuoto = 240.0;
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

  /// Larghezza / altezza dei riquadri delle categorie nella griglia a 2 colonne.
  static const aspettoRiquadro = 1.45;

  /// Lo stesso rapporto quando il riquadro occupa tutta la riga (testo
  /// ingrandito, una colonna): più basso, per non allungare la Dashboard.
  static const aspettoRiquadroLargo = 2.6;

  /// Il margine interno dei riquadri delle categorie.
  static const paddingRiquadro = Spazi.m + Spazi.xs / 2;

  /// L'altezza massima dell'illustrazione 3D nei riquadri delle categorie.
  static const illustrazioneRiquadro = 96.0;

  /// Home personale: dimensioni dei PNG prima di compensarne i margini.
  static const illustrazioneCasaPersonale = 144.0;
  static const illustrazioneFunzione = 72.0;
  static const illustrazioneDiario = 48.0;

  /// Home personale, orbita: lato massimo dell'illustrazione di un modulo e
  /// limiti della Casa al centro.
  static const iconaOrbitaMassima = 96.0;
  static const casaOrbitaMinima = 88.0;
  static const casaOrbitaMassima = 150.0;

  /// Lo spazio nelle card resta invariato quando si riducono le immagini.
  static const altezzaIllustrazioneFunzione = 72.0;

  /// Larghezza / altezza delle illustrazioni delle categorie (1312×1199).
  static const aspettoIllustrazione = 1.1;

  /// La distanza dell'illustrazione dal bordo del riquadro, più piccola del
  /// padding del testo: l'illustrazione si appoggia nell'angolo.
  static const margineIllustrazione = Spazi.xs + Spazi.xs / 2;

  /// Lo spazio minimo tra il testo e l'illustrazione.
  static const distanzaIllustrazione = Spazi.xs;

  /// La parte (in proporzione) dell'angolo in alto a sinistra
  /// dell'illustrazione che può stare accanto al testo: gli oggetti 3D sono
  /// arrotondati, lì l'immagine è trasparente.
  static const angoloLiberoIllustrazione = 0.2;

  /// Quanti riquadri per pagina nel carosello: 2×2 …
  static const riquadriPerPagina = 4;

  /// … oppure 2 quando la griglia è a una colonna.
  static const riquadriPerPaginaUnaColonna = 2;

  /// L'icona 3D del "+" nella card che aggiunge una spesa.
  static const iconaAggiungi = 52.0;

  /// Il bordo tratteggiato della card "+": lunghezza del trattino, spazio
  /// tra due trattini e spessore.
  static const trattino = 7.0;
  static const spazioTrattino = 5.0;
  static const spessoreTratteggio = 1.5;

  /// L'illustrazione 3D in cima ai dialoghi di conferma.
  static const illustrazioneDialogo = 96.0;

  /// I puntini di passi e pagine: lato del puntino e larghezza di quello attivo.
  static const puntino = 6.0;
  static const puntinoAttivo = 20.0;
}

/// Durate e curva delle animazioni (spec §7.8).
abstract final class Movimento {
  /// La compressione rapida di un elemento appena toccato.
  static const tocco = Duration(milliseconds: 90);
  static const breve = Duration(milliseconds: 150);
  static const media = Duration(milliseconds: 250);
  static const curva = Curves.easeOutCubic;

  /// [durata], oppure zero se il telefono chiede di ridurre il movimento.
  static Duration durata(BuildContext context, Duration durata) =>
      MediaQuery.disableAnimationsOf(context) ? Duration.zero : durata;
}
