import 'package:flutter/material.dart';

import '../base/pulsanti.dart';
import '../tokens.dart';

/// L'intestazione delle schermate secondarie (spec §8.7): freccia indietro
/// in un cerchio di vetro, titolo e un'azione facoltativa a destra.
class IntestazioneCasa extends StatelessWidget {
  const IntestazioneCasa({
    super.key,
    required this.titolo,
    this.onIndietro,
    this.azione,
  });

  final String titolo;
  final VoidCallback? onIndietro;

  /// Per esempio "Salva" o l'icona del cestino.
  final Widget? azione;

  @override
  Widget build(BuildContext context) {
    final azione = this.azione;
    return Row(
      children: [
        if (onIndietro != null) ...[
          PulsanteCerchio(
            icona: Icons.arrow_back_rounded,
            etichetta: 'Indietro',
            onPressed: onIndietro,
          ),
          const SizedBox(width: Spazi.xs),
        ],
        Expanded(
          child: Text(
            titolo,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        ?azione,
      ],
    );
  }
}
