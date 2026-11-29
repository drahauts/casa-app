import 'package:flutter/material.dart';

import '../core/categoria_spesa.dart';
import 'immagini.dart';

/// L'icona di ogni categoria (spec §7.2). Colore e icona vanno sempre insieme.
extension AspettoCategoria on CategoriaSpesa {
  /// Illustrazione 3D usata nelle card della Home.
  String get illustrazioneCard => switch (this) {
    CategoriaSpesa.affitto => Immagini.casa,
    CategoriaSpesa.condominio => Immagini.condominio,
    CategoriaSpesa.luce => Immagini.luce,
    CategoriaSpesa.gas => Immagini.fiamma,
    CategoriaSpesa.acqua => Immagini.acqua,
    CategoriaSpesa.internet => Immagini.wifi,
    CategoriaSpesa.manutenzione => Immagini.manutenzione,
    CategoriaSpesa.altro => Immagini.altro,
  };

  IconData get icona => switch (this) {
    CategoriaSpesa.affitto => Icons.home_rounded,
    CategoriaSpesa.condominio => Icons.apartment_rounded,
    CategoriaSpesa.luce => Icons.lightbulb_rounded,
    CategoriaSpesa.gas => Icons.local_fire_department_rounded,
    CategoriaSpesa.acqua => Icons.water_drop_rounded,
    CategoriaSpesa.internet => Icons.wifi_rounded,
    CategoriaSpesa.manutenzione => Icons.build_rounded,
    CategoriaSpesa.altro => Icons.category_rounded,
  };

  /// L'illustrazione PNG, se c'è. Le categorie senza restano con [icona].
  String? get immagine => switch (this) {
    CategoriaSpesa.gas => Immagini.fiamma,
    CategoriaSpesa.luce => Immagini.luce,
    CategoriaSpesa.acqua => Immagini.acqua,
    CategoriaSpesa.internet => Immagini.wifi,
    _ => null,
  };
}

/// Il simbolo di una categoria: l'illustrazione se c'è, altrimenti l'icona
/// nel [colore] dato (o in quello del tema intorno, se è `null`).
class IconaCategoria extends StatelessWidget {
  const IconaCategoria(
    this.categoria, {
    super.key,
    required this.dimensione,
    this.colore,
  });

  final CategoriaSpesa categoria;
  final double dimensione;
  final Color? colore;

  @override
  Widget build(BuildContext context) => switch (categoria.immagine) {
    final percorso? => ImmagineIcona(percorso, dimensione: dimensione),
    null => Icon(categoria.icona, color: colore, size: dimensione),
  };
}

/// I colori di una categoria in un tema: il riquadro e il suo quadratino.
@immutable
class ColoriCategoria {
  const ColoriCategoria({
    required this.sfondo,
    required this.testo,
    required this.bordo,
    required this.icona,
    required this.quadratino,
  });

  /// La sfumatura del riquadro (e del quadratino nelle righe).
  final LinearGradient sfondo;

  /// Il testo sopra il riquadro. Mai il colore della categoria (spec §7.2).
  final Color testo;
  final Color bordo;
  final Color icona;

  /// Il riempimento del quadratino dell'icona dentro il riquadro.
  final Color quadratino;

  static ColoriCategoria lerp(ColoriCategoria a, ColoriCategoria b, double t) {
    return ColoriCategoria(
      sfondo: LinearGradient.lerp(a.sfondo, b.sfondo, t)!,
      testo: Color.lerp(a.testo, b.testo, t)!,
      bordo: Color.lerp(a.bordo, b.bordo, t)!,
      icona: Color.lerp(a.icona, b.icona, t)!,
      quadratino: Color.lerp(a.quadratino, b.quadratino, t)!,
    );
  }
}

// Sfumatura a 160°: dall'alto un po' a sinistra al basso un po' a destra.
const _inizio = Alignment(-0.35, -1);
const _fine = Alignment(0.35, 1);

/// Scuro: dal colore base al 60% alla tonalità 900 al 45%, testo bianco.
const _testoScuro = Color(0xFFFFFFFF);
const _bordoScuro = Color(0x38FFFFFF); // bianco 22%
const _quadratinoScuro = Color(0x29FFFFFF); // bianco 16%

const coloriCategorieScuro = <CategoriaSpesa, ColoriCategoria>{
  CategoriaSpesa.affitto: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0x993B82F6), Color(0x731E3A8A)],
    ),
    testo: _testoScuro,
    bordo: _bordoScuro,
    icona: _testoScuro,
    quadratino: _quadratinoScuro,
  ),
  CategoriaSpesa.condominio: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0x99EC4899), Color(0x73831843)],
    ),
    testo: _testoScuro,
    bordo: _bordoScuro,
    icona: _testoScuro,
    quadratino: _quadratinoScuro,
  ),
  CategoriaSpesa.luce: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0x99EAB308), Color(0x73713F12)],
    ),
    testo: _testoScuro,
    bordo: _bordoScuro,
    icona: _testoScuro,
    quadratino: _quadratinoScuro,
  ),
  CategoriaSpesa.gas: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0x99F97316), Color(0x737C2D12)],
    ),
    testo: _testoScuro,
    bordo: _bordoScuro,
    icona: _testoScuro,
    quadratino: _quadratinoScuro,
  ),
  CategoriaSpesa.acqua: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0x9906B6D4), Color(0x73164E63)],
    ),
    testo: _testoScuro,
    bordo: _bordoScuro,
    icona: _testoScuro,
    quadratino: _quadratinoScuro,
  ),
  CategoriaSpesa.internet: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0x9910B981), Color(0x73064E3B)],
    ),
    testo: _testoScuro,
    bordo: _bordoScuro,
    icona: _testoScuro,
    quadratino: _quadratinoScuro,
  ),
  CategoriaSpesa.manutenzione: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0x99B45309), Color(0x7378350F)],
    ),
    testo: _testoScuro,
    bordo: _bordoScuro,
    icona: _testoScuro,
    quadratino: _quadratinoScuro,
  ),
  CategoriaSpesa.altro: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0x9964748B), Color(0x730F172A)],
    ),
    testo: _testoScuro,
    bordo: _bordoScuro,
    icona: _testoScuro,
    quadratino: _quadratinoScuro,
  ),
};

/// Chiaro: dal pastello 100 al 300 (sfumatura ben visibile), testo scuro,
/// icona in tonalità 700.
const _testoChiaro = Color(0xFF18181B);
const _bordoChiaro = Color(0x0D000000); // nero 5%
const _quadratinoChiaro = Color(0xB3FFFFFF); // bianco 70%

const coloriCategorieChiaro = <CategoriaSpesa, ColoriCategoria>{
  CategoriaSpesa.affitto: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0xFFDBEAFE), Color(0xFF93C5FD)],
    ),
    testo: _testoChiaro,
    bordo: _bordoChiaro,
    icona: Color(0xFF1D4ED8),
    quadratino: _quadratinoChiaro,
  ),
  CategoriaSpesa.condominio: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0xFFFCE7F3), Color(0xFFF9A8D4)],
    ),
    testo: _testoChiaro,
    bordo: _bordoChiaro,
    icona: Color(0xFFBE185D),
    quadratino: _quadratinoChiaro,
  ),
  CategoriaSpesa.luce: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0xFFFEF9C3), Color(0xFFFDE047)],
    ),
    testo: _testoChiaro,
    bordo: _bordoChiaro,
    icona: Color(0xFFA16207),
    quadratino: _quadratinoChiaro,
  ),
  CategoriaSpesa.gas: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0xFFFFEDD5), Color(0xFFFDBA74)],
    ),
    testo: _testoChiaro,
    bordo: _bordoChiaro,
    icona: Color(0xFFC2410C),
    quadratino: _quadratinoChiaro,
  ),
  CategoriaSpesa.acqua: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0xFFCFFAFE), Color(0xFF67E8F9)],
    ),
    testo: _testoChiaro,
    bordo: _bordoChiaro,
    icona: Color(0xFF0E7490),
    quadratino: _quadratinoChiaro,
  ),
  CategoriaSpesa.internet: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0xFFD1FAE5), Color(0xFF6EE7B7)],
    ),
    testo: _testoChiaro,
    bordo: _bordoChiaro,
    icona: Color(0xFF047857),
    quadratino: _quadratinoChiaro,
  ),
  CategoriaSpesa.manutenzione: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0xFFFEF3C7), Color(0xFFFCD34D)],
    ),
    testo: _testoChiaro,
    bordo: _bordoChiaro,
    icona: Color(0xFFB45309),
    quadratino: _quadratinoChiaro,
  ),
  CategoriaSpesa.altro: ColoriCategoria(
    sfondo: LinearGradient(
      begin: _inizio,
      end: _fine,
      colors: [Color(0xFFF1F5F9), Color(0xFFCBD5E1)],
    ),
    testo: _testoChiaro,
    bordo: _bordoChiaro,
    icona: Color(0xFF334155),
    quadratino: _quadratinoChiaro,
  ),
};
