import 'package:flutter/material.dart';

import '../../core/categoria_spesa.dart';
import '../colori.dart';
import '../dashboard/griglia_bento.dart';
import '../liste/quadratino_categoria.dart';
import '../tokens.dart';

/// La scelta della categoria di una spesa (spec §8.7): 8 "pastiglie" con
/// quadratino e nome. Quella scelta ha il bordo `primario` e la spunta.
class SelettoreCategoria extends StatelessWidget {
  const SelettoreCategoria({
    super.key,
    required this.selezionata,
    required this.onScelta,
  });

  final CategoriaSpesa? selezionata;
  final ValueChanged<CategoriaSpesa> onScelta;

  @override
  Widget build(BuildContext context) {
    return GrigliaBento(
      figli: [
        for (final c in CategoriaSpesa.values)
          _Pastiglia(
            categoria: c,
            scelta: c == selezionata,
            onTap: () => onScelta(c),
          ),
      ],
    );
  }
}

class _Pastiglia extends StatelessWidget {
  const _Pastiglia({
    required this.categoria,
    required this.scelta,
    required this.onTap,
  });

  final CategoriaSpesa categoria;
  final bool scelta;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final angoli = BorderRadius.circular(Raggi.medio);
    return Semantics(
      button: true,
      selected: scelta,
      label: categoria.etichetta,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: angoli,
          child: Container(
            constraints: const BoxConstraints(minHeight: Misure.areaMinima),
            padding: const EdgeInsets.all(Spazi.s),
            decoration: BoxDecoration(
              color: c.vetro,
              borderRadius: angoli,
              border: Border.all(
                color: scelta ? c.primario : c.vetroBordo,
                width: scelta ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                QuadratinoCategoria(categoria, dimensione: 32),
                const SizedBox(width: Spazi.s),
                Expanded(
                  child: Text(
                    categoria.etichetta,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
                if (scelta)
                  Icon(Icons.check_rounded, size: 18, color: c.primario),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
