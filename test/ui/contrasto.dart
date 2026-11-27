import 'package:flutter/painting.dart';

/// Il rapporto di contrasto WCAG tra due colori pieni (da 1 a 21).
///
/// Il colore più chiaro va sopra la frazione: (L1 + 0,05) / (L2 + 0,05).
double contrasto(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final chiaro = la > lb ? la : lb;
  final scuro = la > lb ? lb : la;
  return (chiaro + 0.05) / (scuro + 0.05);
}

/// Il colore che si vede quando [colore] (anche semi-trasparente)
/// è disegnato sopra [fondo].
Color sopra(Color colore, Color fondo) => Color.alphaBlend(colore, fondo);
