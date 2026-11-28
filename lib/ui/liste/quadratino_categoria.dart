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
          child: Icon(
            categoria.icona,
            color: colori.icona,
            size: dimensione * 0.55,
          ),
        ),
      ),
    );
  }
}
