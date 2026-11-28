import 'package:flutter/material.dart';

import '../../core/categoria_spesa.dart';
import '../categorie.dart';
import '../colori.dart';
import '../tokens.dart';

/// Il quadratino con l'icona della categoria nelle righe delle liste: un
/// "mini riquadro" con la stessa sfumatura del bento (spec §8.3).
class QuadratinoCategoria extends StatelessWidget {
  const QuadratinoCategoria(
    this.categoria, {
    super.key,
    this.dimensione = Misure.quadratino,
  });

  final CategoriaSpesa categoria;
  final double dimensione;

  @override
  Widget build(BuildContext context) {
    final colori = CasaColori.of(context).categorie[categoria]!;
    return Semantics(
      label: categoria.etichetta,
      child: ExcludeSemantics(
        child: Container(
          width: dimensione,
          height: dimensione,
          decoration: BoxDecoration(
            gradient: colori.sfondo,
            borderRadius: BorderRadius.circular(Raggi.piccolo),
            border: Border.all(color: colori.bordo),
          ),
          alignment: Alignment.center,
          // L'illustrazione ha già margini suoi: può essere un po' più grande.
          child: IconaCategoria(
            categoria,
            dimensione: dimensione * (categoria.immagine == null ? 0.55 : 0.7),
            colore: colori.icona,
          ),
        ),
      ),
    );
  }
}
