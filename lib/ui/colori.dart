import 'package:flutter/material.dart';

import '../core/categoria_spesa.dart';
import 'categorie.dart';

/// I colori del kit che il `ColorScheme` di Material non ha (spec §7.1, §10).
///
/// Si leggono con `CasaColori.of(context)`. Ci sono due istanze fisse,
/// [scuro] e [chiaro]; il tema giusto le mette in `ThemeData.extensions`.
@immutable
class CasaColori extends ThemeExtension<CasaColori> {
  const CasaColori({
    required this.sfondo,
    required this.bagliore1,
    required this.bagliore2,
    required this.vetro,
    required this.vetroBordo,
    required this.superficie,
    required this.testo,
    required this.testoSecondario,
    required this.primario,
    required this.primarioPieno,
    required this.suPrimario,
    required this.errore,
    required this.erroreTesto,
    required this.successo,
    required this.ombra,
    required this.alonePiu,
    required this.sfumatura,
    required this.sfumaturaTotale,
    required this.categorie,
  });

  /// Lo sfondo di tutte le schermate.
  final Color sfondo;

  /// Il bagliore viola in alto a sinistra (colore al picco).
  final Color bagliore1;

  /// Il bagliore azzurro a destra (colore al picco).
  final Color bagliore2;

  /// Il riempimento semi-trasparente di card, righe e barra.
  final Color vetro;

  /// Il bordo di 1 px delle superfici di vetro.
  final Color vetroBordo;

  /// Il colore pieno di fogli dal basso, dialoghi e messaggi brevi.
  final Color superficie;
  final Color testo;
  final Color testoSecondario;

  /// Link, indicatore della barra, focus, switch.
  final Color primario;

  /// Lo sfondo del pulsante principale.
  final Color primarioPieno;

  /// Il testo sopra [primarioPieno] ed [errore] (bianco).
  final Color suPrimario;

  /// Sfondo di badge "Scaduta" e pulsanti distruttivi.
  final Color errore;

  /// Testo di errore ("Scaduta il 25 nov", errori dei campi).
  final Color erroreTesto;

  /// "Pagata", "Fatta".
  final Color successo;

  /// L'ombra leggera di card e barra (trasparente nel tema scuro).
  final Color ombra;

  /// L'alone colorato del pulsante +.
  final Color alonePiu;

  /// Pulsante +, avatar senza foto e Home centrale della barra personale.
  final LinearGradient sfumatura;

  /// Il numero del totale.
  final LinearGradient sfumaturaTotale;
  final Map<CategoriaSpesa, ColoriCategoria> categorie;

  /// Vetro illuminato dai bagliori esistenti, nei due temi.
  LinearGradient get sfumaturaVetro => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color.alphaBlend(bagliore1.withValues(alpha: bagliore1.a * 0.45), vetro),
      vetro,
      Color.alphaBlend(bagliore2.withValues(alpha: bagliore2.a * 0.45), vetro),
    ],
  );

  static const scuro = CasaColori(
    sfondo: Color(0xFF0A0A14),
    bagliore1: Color(0x668B5CF6), // 40%
    bagliore2: Color(0x4D0EA5E9), // 30%
    vetro: Color(0x0FFFFFFF), // bianco 6%
    vetroBordo: Color(0x24FFFFFF), // bianco 14%
    superficie: Color(0xFF1C1B2E),
    testo: Color(0xFFF4F4F5),
    testoSecondario: Color(0xFFBEBEC6),
    primario: Color(0xFFC4B5FD),
    primarioPieno: Color(0xFF7C3AED),
    suPrimario: Color(0xFFFFFFFF),
    errore: Color(0xFFDC2626),
    erroreTesto: Color(0xFFFCA5A5),
    successo: Color(0xFF6EE7B7),
    ombra: Color(0x00000000),
    alonePiu: Color(0x808B5CF6), // 50%
    sfumatura: _sfumatura,
    sfumaturaTotale: LinearGradient(
      colors: [Color(0xFFFFFFFF), Color(0xFFC4B5FD), Color(0xFF7DD3FC)],
    ),
    categorie: coloriCategorieScuro,
  );

  static const chiaro = CasaColori(
    sfondo: Color(0xFFF6F4FC),
    bagliore1: Color(0x388B5CF6), // 22%
    bagliore2: Color(0x2E0EA5E9), // 18%
    vetro: Color(0xBFFFFFFF), // bianco 75%
    vetroBordo: Color(0x2E8B5CF6), // viola 18%
    superficie: Color(0xFFFFFFFF),
    testo: Color(0xFF18181B),
    testoSecondario: Color(0xFF52525B),
    primario: Color(0xFF6D28D9),
    primarioPieno: Color(0xFF6D28D9),
    suPrimario: Color(0xFFFFFFFF),
    errore: Color(0xFFDC2626),
    erroreTesto: Color(0xFFB91C1C),
    successo: Color(0xFF065F46),
    ombra: Color(0x148B5CF6), // viola 8%
    alonePiu: Color(0x808B5CF6), // 50%
    sfumatura: _sfumatura,
    sfumaturaTotale: LinearGradient(
      colors: [Color(0xFF4C1D95), Color(0xFF7C3AED), Color(0xFF0369A1)],
    ),
    categorie: coloriCategorieChiaro,
  );

  static const _sfumatura = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B5CF6), Color(0xFF0EA5E9)],
  );

  /// Velo sul gradiente dei pulsanti per dare contrasto al testo bianco.
  static const veloPulsantePrimario = Color(0x47000000);

  /// Carta opaca anche in dark mode: mantiene l'inchiostro del tema chiaro.
  /// Le tre varianti riprendono il riferimento della schermata Attività.
  static const postIt = [
    ColoriPostIt(
      cartaChiara: Color(0xFFFFEDF2),
      carta: Color(0xFFFAD0DF),
      cartaScura: Color(0xFFF4B0CC),
      puntinaChiara: Color(0xFFFF91B2),
      puntina: Color(0xFFF6457B),
      puntinaScura: Color(0xFFBF174D),
    ),
    ColoriPostIt(
      cartaChiara: Color(0xFFFFF5DF),
      carta: Color(0xFFFFEAB4),
      cartaScura: Color(0xFFFFDE8C),
      puntinaChiara: Color(0xFFFFDE72),
      puntina: Color(0xFFFFBD25),
      puntinaScura: Color(0xFFD38A05),
    ),
    ColoriPostIt(
      cartaChiara: Color(0xFFF0E7FF),
      carta: Color(0xFFE0CDFA),
      cartaScura: Color(0xFFCDB0F5),
      puntinaChiara: Color(0xFFC68AFF),
      puntina: Color(0xFF9D45F4),
      puntinaScura: Color(0xFF6B20BB),
    ),
  ];

  /// L'ombra della carta e delle puntine deve restare visibile anche al buio.
  static const ombraCarta = Color(0xFF171126);
  static const testoSecondarioCarta = Color(0xFF4E405C);
  static const erroreCarta = Color(0xFF911530);
  static const metalloPuntina = Color(0xFF8C8994);
  static const riflessoCarta = Color(0xFFFFFFFF);

  /// I colori del tema corrente. Se il tema non ha l'estensione (per esempio
  /// in un test con un `MaterialApp` semplice), sceglie in base alla luminosità.
  static CasaColori of(BuildContext context) {
    final tema = Theme.of(context);
    return tema.extension<CasaColori>() ??
        (tema.brightness == Brightness.dark ? scuro : chiaro);
  }

  @override
  CasaColori copyWith({
    Color? sfondo,
    Color? bagliore1,
    Color? bagliore2,
    Color? vetro,
    Color? vetroBordo,
    Color? superficie,
    Color? testo,
    Color? testoSecondario,
    Color? primario,
    Color? primarioPieno,
    Color? suPrimario,
    Color? errore,
    Color? erroreTesto,
    Color? successo,
    Color? ombra,
    Color? alonePiu,
    LinearGradient? sfumatura,
    LinearGradient? sfumaturaTotale,
    Map<CategoriaSpesa, ColoriCategoria>? categorie,
  }) {
    return CasaColori(
      sfondo: sfondo ?? this.sfondo,
      bagliore1: bagliore1 ?? this.bagliore1,
      bagliore2: bagliore2 ?? this.bagliore2,
      vetro: vetro ?? this.vetro,
      vetroBordo: vetroBordo ?? this.vetroBordo,
      superficie: superficie ?? this.superficie,
      testo: testo ?? this.testo,
      testoSecondario: testoSecondario ?? this.testoSecondario,
      primario: primario ?? this.primario,
      primarioPieno: primarioPieno ?? this.primarioPieno,
      suPrimario: suPrimario ?? this.suPrimario,
      errore: errore ?? this.errore,
      erroreTesto: erroreTesto ?? this.erroreTesto,
      successo: successo ?? this.successo,
      ombra: ombra ?? this.ombra,
      alonePiu: alonePiu ?? this.alonePiu,
      sfumatura: sfumatura ?? this.sfumatura,
      sfumaturaTotale: sfumaturaTotale ?? this.sfumaturaTotale,
      categorie: categorie ?? this.categorie,
    );
  }

  /// Serve a Flutter per animare il passaggio da un tema all'altro.
  @override
  CasaColori lerp(covariant CasaColori? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return CasaColori(
      sfondo: c(sfondo, other.sfondo),
      bagliore1: c(bagliore1, other.bagliore1),
      bagliore2: c(bagliore2, other.bagliore2),
      vetro: c(vetro, other.vetro),
      vetroBordo: c(vetroBordo, other.vetroBordo),
      superficie: c(superficie, other.superficie),
      testo: c(testo, other.testo),
      testoSecondario: c(testoSecondario, other.testoSecondario),
      primario: c(primario, other.primario),
      primarioPieno: c(primarioPieno, other.primarioPieno),
      suPrimario: c(suPrimario, other.suPrimario),
      errore: c(errore, other.errore),
      erroreTesto: c(erroreTesto, other.erroreTesto),
      successo: c(successo, other.successo),
      ombra: c(ombra, other.ombra),
      alonePiu: c(alonePiu, other.alonePiu),
      sfumatura: LinearGradient.lerp(sfumatura, other.sfumatura, t)!,
      sfumaturaTotale: LinearGradient.lerp(
        sfumaturaTotale,
        other.sfumaturaTotale,
        t,
      )!,
      categorie: {
        for (final cat in CategoriaSpesa.values)
          cat: ColoriCategoria.lerp(categorie[cat]!, other.categorie[cat]!, t),
      },
    );
  }
}

/// Colori del solo post-it, centralizzati insieme agli altri colori di Casa.
@immutable
class ColoriPostIt {
  const ColoriPostIt({
    required this.cartaChiara,
    required this.carta,
    required this.cartaScura,
    required this.puntinaChiara,
    required this.puntina,
    required this.puntinaScura,
  });

  final Color cartaChiara;
  final Color carta;
  final Color cartaScura;
  final Color puntinaChiara;
  final Color puntina;
  final Color puntinaScura;

  LinearGradient get superficie => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cartaChiara, carta, cartaScura],
    stops: const [0, 0.58, 1],
  );
}
