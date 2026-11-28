import 'package:flutter/material.dart';

import '../../core/categoria_spesa.dart';
import '../base/superficie_vetro.dart';
import '../categorie.dart';
import '../formati.dart';
import '../tokens.dart';

/// I dati di presentazione di una card, separati dal widget che la disegna.
@immutable
class DatiRiquadroCategoria {
  const DatiRiquadroCategoria({
    required this.categoria,
    required this.importo,
    required this.illustrazione,
    required this.colori,
    this.stimata = false,
  });

  factory DatiRiquadroCategoria.perCategoria({
    required CategoriaSpesa categoria,
    required num importo,
    required ColoriCategoria colori,
    bool stimata = false,
  }) => DatiRiquadroCategoria(
    categoria: categoria,
    importo: importo,
    illustrazione: categoria.illustrazioneCard,
    colori: colori,
    stimata: stimata,
  );

  final CategoriaSpesa categoria;
  final num importo;
  final String illustrazione;
  final ColoriCategoria colori;
  final bool stimata;

  String get titolo => categoria.etichetta;
}

/// Card riutilizzabile per tutte le categorie mostrate nella Home.
class RiquadroCategoria extends StatelessWidget {
  const RiquadroCategoria({super.key, required this.dati, this.onTap});

  final DatiRiquadroCategoria dati;
  final VoidCallback? onTap;

  CategoriaSpesa get categoria => dati.categoria;

  @override
  Widget build(BuildContext context) {
    final testi = Theme.of(context).textTheme;
    final scalaTesto = MediaQuery.textScalerOf(context).scale(1);
    final altezza = (156 + ((scalaTesto - 1) * 48).clamp(0.0, 24.0)).toDouble();

    return SuperficieVetro(
      raggio: Raggi.grande,
      padding: const EdgeInsets.all(Spazi.m + Spazi.xs),
      sfumatura: dati.colori.sfondo,
      bordo: dati.colori.bordo,
      onTap: onTap,
      child: SizedBox(
        height: altezza,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              dati.titolo,
              style: testi.labelMedium!.copyWith(color: dati.colori.testo),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formattaImporto(dati.importo, stimato: dati.stimata),
                style: testi.titleLarge!.copyWith(color: dati.colori.testo),
              ),
            ),
            const Spacer(),
            Align(
              alignment: Alignment.bottomRight,
              child: SizedBox(
                width: 104,
                height: 80,
                child: Image.asset(
                  dati.illustrazione,
                  fit: BoxFit.contain,
                  alignment: Alignment.bottomRight,
                  cacheWidth: (104 * MediaQuery.devicePixelRatioOf(context))
                      .ceil(),
                  excludeFromSemantics: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
