import 'package:flutter/material.dart';

import '../base/superficie_vetro.dart';
import '../colori.dart';
import '../immagini.dart';
import '../tokens.dart';

/// Una riga delle Impostazioni (spec §8.7): icona, testo e, a destra, un
/// controllo ([finale], per esempio uno `Switch`), un [valore] o la freccia.
class RigaImpostazione extends StatelessWidget {
  const RigaImpostazione({
    super.key,
    required this.icona,
    required this.testo,
    this.immagine,
    this.valore,
    this.finale,
    this.onTap,
  });

  final IconData icona;

  /// Un'illustrazione PNG da mostrare al posto di [icona].
  final String? immagine;
  final String testo;
  final String? valore;
  final Widget? finale;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final testi = Theme.of(context).textTheme;
    final valore = this.valore;
    return SuperficieVetro(
      padding: const EdgeInsets.symmetric(
        horizontal: Spazi.l,
        vertical: Spazi.xs,
      ),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: Misure.areaMinima),
        child: Row(
          children: [
            if (immagine case final percorso?)
              ImmagineIcona(percorso, dimensione: 26)
            else
              Icon(icona, color: c.testoSecondario, size: 22),
            const SizedBox(width: Spazi.m),
            Expanded(child: Text(testo, style: testi.bodyLarge)),
            if (valore != null) ...[
              const SizedBox(width: Spazi.s),
              Text(valore, style: testi.bodySmall),
            ],
            if (finale != null)
              finale!
            else if (onTap != null)
              Icon(Icons.chevron_right_rounded, color: c.testoSecondario),
          ],
        ),
      ),
    );
  }
}
