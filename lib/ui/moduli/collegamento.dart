import 'package:flutter/material.dart';

import '../base/superficie_vetro.dart';
import '../colori.dart';
import '../tokens.dart';

/// Il collegamento tra una spesa e un'attività (spec §8.7): toccandolo si
/// apre il dettaglio dell'altro elemento.
class CollegamentoSpesaAttivita extends StatelessWidget {
  const CollegamentoSpesaAttivita({
    super.key,
    required this.titolo,
    required this.onTap,
  });

  final String titolo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    return SuperficieVetro(
      padding: const EdgeInsets.symmetric(
        horizontal: Spazi.l,
        vertical: Spazi.m,
      ),
      onTap: onTap,
      child: Row(
        children: [
          Icon(Icons.link_rounded, color: c.primario),
          const SizedBox(width: Spazi.m),
          Expanded(
            child: Text(titolo, style: Theme.of(context).textTheme.bodyLarge),
          ),
          Icon(Icons.chevron_right_rounded, color: c.testoSecondario),
        ],
      ),
    );
  }
}
