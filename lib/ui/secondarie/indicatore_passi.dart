import 'package:flutter/material.dart';

import '../colori.dart';
import '../tokens.dart';

/// I puntini dei passi dell'onboarding (spec §8.7): quello attivo è
/// allungato e `primario`.
class IndicatorePassi extends StatelessWidget {
  const IndicatorePassi({
    super.key,
    required this.totale,
    required this.attivo,
  });

  final int totale;

  /// Da 0 a [totale] - 1.
  final int attivo;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final durata = Movimento.durata(context, Movimento.media);
    return Semantics(
      label: 'Passo ${attivo + 1} di $totale',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < totale; i++)
            AnimatedContainer(
              duration: durata,
              curve: Movimento.curva,
              margin: const EdgeInsets.symmetric(horizontal: Spazi.xs / 2),
              width: i == attivo ? 20 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == attivo
                    ? c.primario
                    : c.testoSecondario.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(Raggi.pillola),
              ),
            ),
        ],
      ),
    );
  }
}
