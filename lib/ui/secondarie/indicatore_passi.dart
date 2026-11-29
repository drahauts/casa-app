import 'package:flutter/material.dart';

import '../colori.dart';
import '../tokens.dart';

/// I puntini dei passi dell'onboarding (spec §8.7) e delle pagine del
/// carosello delle categorie: quello attivo è allungato e `primario`.
class IndicatorePassi extends StatelessWidget {
  const IndicatorePassi({
    super.key,
    required this.totale,
    required this.attivo,
    this.etichetta = 'Passo',
  });

  final int totale;

  /// Da 0 a [totale] - 1.
  final int attivo;

  /// Per i lettori di schermo: "{etichetta} 2 di 4".
  final String etichetta;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final durata = Movimento.durata(context, Movimento.media);
    return Semantics(
      label: '$etichetta ${attivo + 1} di $totale',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < totale; i++)
            AnimatedContainer(
              duration: durata,
              curve: Movimento.curva,
              margin: const EdgeInsets.symmetric(horizontal: Spazi.xs / 2),
              width: i == attivo ? Misure.puntinoAttivo : Misure.puntino,
              height: Misure.puntino,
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
