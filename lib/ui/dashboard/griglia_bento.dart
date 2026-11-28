import 'package:flutter/material.dart';

import '../tokens.dart';

/// La griglia dei riquadri: 2 colonne, oppure 1 colonna quando il testo del
/// telefono è ingrandito da 1,3× in su (spec §9).
///
/// Non usa `GridView`: le celle di una griglia hanno un'altezza fissa, qui
/// invece ogni riga è alta quanto il suo riquadro più alto.
class GrigliaBento extends StatelessWidget {
  const GrigliaBento({super.key, required this.figli});

  final List<Widget> figli;

  @override
  Widget build(BuildContext context) {
    final unaColonna =
        MediaQuery.textScalerOf(context).scale(1) >= Misure.scalaUnaColonna;
    final colonne = unaColonna ? 1 : 2;
    final righe = <Widget>[];
    for (var i = 0; i < figli.length; i += colonne) {
      if (righe.isNotEmpty) righe.add(const SizedBox(height: Spazi.m));
      if (colonne == 1) {
        righe.add(figli[i]);
        continue;
      }
      righe.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: figli[i]),
              const SizedBox(width: Spazi.m),
              Expanded(
                child: i + 1 < figli.length
                    ? figli[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: righe,
    );
  }
}
