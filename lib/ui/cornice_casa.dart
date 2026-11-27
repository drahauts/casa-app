import 'package:flutter/material.dart';

import 'colori.dart';
import 'tokens.dart';

/// Avvolge tutta l'app (`MaterialApp.builder`):
/// - sul web, in una finestra larga, l'app resta larga come un telefono e
///   centrata (spec §4);
/// - il testo del telefono si ingrandisce al massimo fino a 1,5× (spec §9).
class CorniceCasa extends StatelessWidget {
  const CorniceCasa({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: CasaColori.of(context).sfondo,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Misure.larghezzaMassima),
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: Misure.scalaMassimaTesto,
            child: child,
          ),
        ),
      ),
    );
  }
}
