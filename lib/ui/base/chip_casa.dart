import 'package:flutter/material.dart';

import '../colori.dart';
import '../tokens.dart';

enum VarianteChip { neutra, errore, successo, stimata }

/// Chip e badge del kit (spec §8.6): una pillola con un testo breve.
class ChipCasa extends StatelessWidget {
  const ChipCasa(
    this.testo, {
    super.key,
    this.variante = VarianteChip.neutra,
  });

  final String testo;
  final VarianteChip variante;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final (sfondo, bordo, colore) = switch (variante) {
      VarianteChip.neutra => (c.vetro, c.vetroBordo, c.testo),
      VarianteChip.errore => (c.errore, c.errore, c.suPrimario),
      VarianteChip.successo => (c.vetro, c.successo, c.successo),
      VarianteChip.stimata => (c.vetro, c.testoSecondario, c.testoSecondario),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: sfondo,
        borderRadius: BorderRadius.circular(Raggi.pillola),
        border: Border.all(color: bordo),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Spazi.s + Spazi.xs / 2,
          vertical: Spazi.xs,
        ),
        child: Text(
          testo,
          style: Theme.of(context).textTheme.labelSmall!.copyWith(color: colore),
        ),
      ),
    );
  }
}
