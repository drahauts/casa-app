import 'package:flutter/material.dart';

import '../base/superficie_vetro.dart';
import '../colori.dart';
import '../tokens.dart';

/// Il codice d'invito della casa (spec §8.7): grande, con le lettere
/// spaziate e le cifre a larghezza fissa, più "Copia" e "Rigenera".
class CardCodiceInvito extends StatelessWidget {
  const CardCodiceInvito({
    super.key,
    required this.codice,
    required this.onCopia,
    this.onRigenera,
  });

  final String codice;
  final VoidCallback onCopia;

  /// Null = niente pulsante "Rigenera" (per ora non esiste la funzione).
  final VoidCallback? onRigenera;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final testi = Theme.of(context).textTheme;
    return SuperficieVetro(
      raggio: Raggi.extra,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Un solo testo: "Codice invito: ABCD2345". Se lo spazio non basta,
          // il codice va a capo sotto l'etichetta.
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Codice invito: ',
                  style: testi.labelMedium!.copyWith(color: c.testoSecondario),
                ),
                TextSpan(
                  text: codice,
                  style: testi.headlineSmall!.copyWith(
                    letterSpacing: 4,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Spazi.s),
          Wrap(
            spacing: Spazi.s,
            children: [
              TextButton.icon(
                onPressed: onCopia,
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copia'),
              ),
              if (onRigenera != null)
                TextButton.icon(
                  onPressed: onRigenera,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Rigenera'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
