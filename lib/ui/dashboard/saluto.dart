import 'package:flutter/material.dart';

import '../base/pulsanti.dart';
import '../tokens.dart';

/// "Bentornato," e sotto "{nome} 👋", con un'eventuale azione a destra.
class Saluto extends StatelessWidget {
  const Saluto({
    super.key,
    required this.nome,
    this.onImpostazioni,
    this.azione,
  });

  final String nome;
  final VoidCallback? onImpostazioni;
  final Widget? azione;

  @override
  Widget build(BuildContext context) {
    final testi = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bentornato,', style: testi.bodySmall),
              const SizedBox(height: Spazi.xs / 2),
              Text('$nome 👋', style: testi.headlineSmall),
            ],
          ),
        ),
        if (azione != null || onImpostazioni != null) ...[
          const SizedBox(width: Spazi.s),
          azione ??
              PulsanteCerchio(
                icona: Icons.settings_rounded,
                etichetta: 'Impostazioni',
                onPressed: onImpostazioni,
              ),
        ],
      ],
    );
  }
}
