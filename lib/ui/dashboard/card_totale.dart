import 'package:flutter/material.dart';

import '../base/chip_casa.dart';
import '../base/superficie_vetro.dart';
import '../base/testo_sfumato.dart';
import '../colori.dart';
import '../formati.dart';
import '../immagini.dart';
import '../tokens.dart';

/// La card in cima alla Dashboard: quanto c'è da pagare nel mese (spec §8.2).
class CardTotale extends StatelessWidget {
  const CardTotale({
    super.key,
    required this.mese,
    required this.totale,
    this.stimato = false,
    this.scadute = 0,
    this.spese = 0,
    this.stimate = 0,
  });

  /// Un giorno qualsiasi del mese mostrato.
  final DateTime mese;
  final num totale;

  /// Se almeno un importo è stimato: il totale ha "~" davanti.
  final bool stimato;
  final int scadute;
  final int spese;
  final int stimate;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final testi = Theme.of(context).textTheme;
    final vuota = spese == 0;
    return SuperficieVetro(
      raggio: Raggi.extra,
      padding: const EdgeInsets.all(Spazi.l + Spazi.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Da pagare a ${formattaMese(mese)}',
                  style: testi.bodySmall,
                ),
              ),
              const SizedBox(width: Spazi.s),
              const ImmagineIcona(Immagini.portafoglio, dimensione: 36),
            ],
          ),
          const SizedBox(height: Spazi.xs),
          // Con il testo ingrandito l'importo si rimpicciolisce invece di
          // andare a capo o uscire dalla card.
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: TestoSfumato(
              formattaImporto(vuota ? 0 : totale, stimato: !vuota && stimato),
              stile: testi.displaySmall!,
              sfumatura: c.sfumaturaTotale,
            ),
          ),
          const SizedBox(height: Spazi.m),
          Wrap(
            spacing: Spazi.s,
            runSpacing: Spazi.s,
            children: vuota
                ? const [
                    ChipCasa(
                      'Tutto pagato 🎉',
                      variante: VarianteChip.successo,
                    ),
                  ]
                : [
                    if (scadute > 0)
                      ChipCasa(
                        plurale(scadute, 'scaduta', 'scadute'),
                        variante: VarianteChip.errore,
                      ),
                    ChipCasa(plurale(spese, 'spesa', 'spese')),
                    if (stimate > 0)
                      ChipCasa(
                        plurale(stimate, 'stimata', 'stimate'),
                        variante: VarianteChip.stimata,
                      ),
                  ],
          ),
        ],
      ),
    );
  }
}
