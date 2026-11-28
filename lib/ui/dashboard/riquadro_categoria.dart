import 'package:flutter/material.dart';

import '../../core/categoria_spesa.dart';
import '../base/chip_casa.dart';
import '../base/superficie_vetro.dart';
import '../categorie.dart';
import '../colori.dart';
import '../formati.dart';
import '../tokens.dart';

/// Un riquadro del "bento": una categoria con il totale del mese
/// (spec §8.2). Il colore della categoria è solo sullo sfondo, mai sul testo.
class RiquadroCategoria extends StatelessWidget {
  const RiquadroCategoria({
    super.key,
    required this.categoria,
    required this.totale,
    required this.spese,
    this.stimata = false,
    this.scaduta = false,
    this.onTap,
  });

  final CategoriaSpesa categoria;
  final num totale;
  final int spese;
  final bool stimata;
  final bool scaduta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colori = CasaColori.of(context).categorie[categoria]!;
    final testi = Theme.of(context).textTheme;
    final conteggio = plurale(spese, 'spesa', 'spese');
    return SuperficieVetro(
      raggio: Raggi.grande,
      padding: const EdgeInsets.all(Spazi.m + Spazi.xs),
      sfumatura: colori.sfondo,
      bordo: colori.bordo,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Niente Spacer: con lo Spacer il badge riceveva solo metà dello
          // spazio libero e "Scaduta" andava a capo.
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: Misure.quadratino,
                height: Misure.quadratino,
                decoration: BoxDecoration(
                  color: colori.quadratino,
                  borderRadius: BorderRadius.circular(Raggi.piccolo),
                ),
                alignment: Alignment.center,
                child: IconaCategoria(
                  categoria,
                  dimensione: categoria.immagine == null ? 22 : 28,
                  colore: colori.icona,
                ),
              ),
              if (scaduta)
                const Flexible(
                  child: ChipCasa('Scaduta', variante: VarianteChip.errore),
                ),
            ],
          ),
          const SizedBox(height: Spazi.s + Spazi.xs),
          Text(
            categoria.etichetta,
            style: testi.labelMedium!.copyWith(color: colori.testo),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formattaImporto(totale, stimato: stimata),
              style: testi.titleLarge!.copyWith(color: colori.testo),
            ),
          ),
          Text(
            stimata ? '$conteggio · stimata' : conteggio,
            style: testi.bodySmall!.copyWith(color: colori.testo),
          ),
        ],
      ),
    );
  }
}
