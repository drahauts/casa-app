import 'package:flutter/material.dart';

import '../colori.dart';
import '../tokens.dart';

/// Il "mattone" di base del kit: vetro "finto" (riempimento semi-trasparente
/// + bordo di 1 px), **senza sfocatura** (spec §7.6, §8.1).
///
/// Con [sfumatura] il riempimento diventa una sfumatura (riquadri delle
/// categorie). Con [onTap] la superficie si può toccare.
class SuperficieVetro extends StatelessWidget {
  const SuperficieVetro({
    super.key,
    required this.child,
    this.raggio = Raggi.medio,
    this.padding = const EdgeInsets.all(Spazi.l),
    this.sfumatura,
    this.bordo,
    this.onTap,
  });

  final Widget child;
  final double raggio;
  final EdgeInsetsGeometry padding;
  final Gradient? sfumatura;
  final Color? bordo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final angoli = BorderRadius.circular(raggio);
    Widget contenuto = Padding(padding: padding, child: child);
    if (onTap != null) {
      contenuto = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: angoli,
          child: contenuto,
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: sfumatura == null ? c.vetro : null,
        gradient: sfumatura,
        borderRadius: angoli,
        border: Border.all(color: bordo ?? c.vetroBordo),
        boxShadow: [
          // Nel tema scuro `ombra` è trasparente: l'ombra non si vede.
          BoxShadow(color: c.ombra, blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      child: ClipRRect(borderRadius: angoli, child: contenuto),
    );
  }
}
