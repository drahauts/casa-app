import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/categoria_spesa.dart';
import '../base/superficie_vetro.dart';
import '../categorie.dart';
import '../formati.dart';
import '../tokens.dart';

/// I dati di presentazione di una card, separati dal widget che la disegna.
@immutable
class DatiRiquadroCategoria {
  const DatiRiquadroCategoria({
    required this.categoria,
    required this.importo,
    required this.illustrazione,
    required this.colori,
    this.stimata = false,
  });

  factory DatiRiquadroCategoria.perCategoria({
    required CategoriaSpesa categoria,
    required num importo,
    required ColoriCategoria colori,
    bool stimata = false,
  }) => DatiRiquadroCategoria(
    categoria: categoria,
    importo: importo,
    illustrazione: categoria.illustrazioneCard,
    colori: colori,
    stimata: stimata,
  );

  final CategoriaSpesa categoria;
  final num importo;
  final String illustrazione;
  final ColoriCategoria colori;
  final bool stimata;

  String get titolo => categoria.etichetta;
}

/// Card riutilizzabile per tutte le categorie mostrate nella Home: titolo e
/// importo in alto a sinistra, illustrazione 3D in basso a destra.
///
/// L'altezza segue la larghezza ([aspetto]), quindi la card è uguale in ogni
/// cella della griglia. L'illustrazione è grande quanto possibile senza mai
/// sovrapporsi al testo (vedi [_LayoutRiquadro]).
class RiquadroCategoria extends StatelessWidget {
  const RiquadroCategoria({
    super.key,
    required this.dati,
    this.onTap,
    this.aspetto = Misure.aspettoRiquadro,
  });

  final DatiRiquadroCategoria dati;
  final VoidCallback? onTap;

  /// Larghezza / altezza della card.
  final double aspetto;

  CategoriaSpesa get categoria => dati.categoria;

  @override
  Widget build(BuildContext context) {
    final testi = Theme.of(context).textTheme;
    final stileTesto = TextStyle(color: dati.colori.testo);

    return AspectRatio(
      aspectRatio: aspetto,
      child: SuperficieVetro(
        raggio: Raggi.grande,
        padding: EdgeInsets.zero,
        sfumatura: dati.colori.sfondo,
        bordo: dati.colori.bordo,
        onTap: onTap,
        child: CustomMultiChildLayout(
          delegate: _LayoutRiquadro(),
          children: [
            LayoutId(
              id: _Parte.titolo,
              child: Text(
                dati.titolo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: testi.labelMedium!.merge(stileTesto),
              ),
            ),
            LayoutId(
              id: _Parte.importo,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  formattaImporto(dati.importo, stimato: dati.stimata),
                  style: testi.titleLarge!.merge(stileTesto),
                ),
              ),
            ),
            LayoutId(
              id: _Parte.illustrazione,
              child: Image.asset(
                dati.illustrazione,
                fit: BoxFit.contain,
                alignment: Alignment.bottomRight,
                cacheWidth:
                    (Misure.illustrazioneRiquadro *
                            Misure.aspettoIllustrazione *
                            MediaQuery.devicePixelRatioOf(context))
                        .ceil(),
                excludeFromSemantics: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _Parte { titolo, importo, illustrazione }

/// Titolo e importo in alto a sinistra; poi l'illustrazione nell'angolo in
/// basso a destra, grande quanto basta a non toccare nessuno dei due.
///
/// Un rettangolo di testo non tocca l'illustrazione se le sta a sinistra
/// oppure sopra. Il confronto si fa con l'illustrazione senza il suo angolo
/// in alto a sinistra ([Misure.angoloLiberoIllustrazione]), che negli
/// oggetti 3D è trasparente. Per ogni testo si prende la misura più grande
/// che rispetta una delle due condizioni, poi la più piccola di tutte.
class _LayoutRiquadro extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    const p = Misure.paddingRiquadro;
    final testo = BoxConstraints(maxWidth: math.max(0, size.width - p * 2));

    final titolo = layoutChild(_Parte.titolo, testo);
    positionChild(_Parte.titolo, const Offset(p, p));
    final importo = layoutChild(_Parte.importo, testo);
    positionChild(_Parte.importo, Offset(p, p + titolo.height));

    const m = Misure.margineIllustrazione;
    const d = Misure.distanzaIllustrazione;
    const r = Misure.aspettoIllustrazione;
    const pieno = 1 - Misure.angoloLiberoIllustrazione;
    double altezzaMassima(double destra, double basso) => math.max(
      // A destra del testo …
      (size.width - m - destra - d) / (r * pieno),
      // … oppure sotto.
      (size.height - m - basso - d) / pieno,
    );
    final altezza = [
      Misure.illustrazioneRiquadro,
      size.height - m * 2,
      (size.width - m * 2) / r,
      altezzaMassima(p + titolo.width, p + titolo.height),
      altezzaMassima(p + importo.width, p + titolo.height + importo.height),
    ].reduce(math.min).clamp(0.0, double.infinity);
    final illustrazione = Size(altezza * r, altezza);
    layoutChild(_Parte.illustrazione, BoxConstraints.tight(illustrazione));
    positionChild(
      _Parte.illustrazione,
      Offset(
        size.width - m - illustrazione.width,
        size.height - m - illustrazione.height,
      ),
    );
  }

  @override
  bool shouldRelayout(_LayoutRiquadro oldDelegate) => false;
}
