import 'package:flutter/material.dart';

import '../colori.dart';

/// Lo sfondo di ogni schermata principale: il colore `sfondo` più i due
/// bagliori, che restano fermi quando il contenuto scorre (spec §7.6, §8.1).
class SfondoCasa extends StatelessWidget {
  const SfondoCasa({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    return ColoredBox(
      color: c.sfondo,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // I bagliori sono solo decorazione: niente semantica, niente tocchi.
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(-1, -1),
                  radius: 0.9,
                  colors: [c.bagliore1, c.bagliore1.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(1, -0.2),
                  radius: 0.9,
                  colors: [c.bagliore2, c.bagliore2.withValues(alpha: 0)],
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}
