import 'package:flutter/material.dart';

import '../base/superficie_vetro.dart';
import '../colori.dart';
import '../tokens.dart';

/// Il codice d'invito della casa, con lettere spaziate e cifre a larghezza fissa.
/// Toccando il codice lo si copia negli appunti.
/// "Rigenera" opzionale.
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
          Semantics(
            button: true,
            hint: 'Tocca per copiare il codice',
            child: InkWell(
              onTap: onCopia,
              borderRadius: BorderRadius.circular(Raggi.medio),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: Spazi.s),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Codice invito: ',
                        style: testi.labelMedium!.copyWith(
                          color: c.testoSecondario,
                        ),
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
              ),
            ),
          ),
          if (onRigenera != null)
            Wrap(
              spacing: Spazi.s,
              children: [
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
