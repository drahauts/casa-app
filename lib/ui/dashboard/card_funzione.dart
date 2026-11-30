import 'package:flutter/material.dart';

import '../colori.dart';
import '../immagini.dart';
import '../tokens.dart';
import '../base/superficie_vetro.dart';

/// Un ingresso illustrato nella Home personale. Le quattro funzioni
/// condividono proporzioni, feedback Material e una sola etichetta accessibile.
class CardFunzione extends StatelessWidget {
  const CardFunzione({
    super.key,
    required this.titolo,
    required this.immagine,
    required this.onTap,
  });

  final String titolo;
  final String immagine;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    return Semantics(
      button: true,
      label: titolo,
      onTap: onTap,
      excludeSemantics: true,
      child: SuperficieVetro(
        raggio: Raggi.extra,
        sfumatura: c.sfumaturaVetro,
        bordo: c.primario.withValues(alpha: 0.32),
        padding: const EdgeInsets.all(Spazi.s),
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: Misure.illustrazioneRiquadro - Spazi.xl,
              child: Center(
                child: ImmagineIcona.illustrata(
                  immagine,
                  dimensione: Misure.illustrazioneRiquadro - Spazi.m,
                ),
              ),
            ),
            const SizedBox(height: Spazi.xs),
            Text(
              titolo,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
