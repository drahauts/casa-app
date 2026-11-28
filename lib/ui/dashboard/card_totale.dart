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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final larghezzaPortafoglio = constraints.maxWidth * .43;
          final scalaTesto = MediaQuery.textScalerOf(context).scale(1);
          final altezza = (constraints.maxWidth * .28 + (scalaTesto - 1) * 270)
              .clamp(132.0, 260.0)
              .toDouble();
          return ConstrainedBox(
            constraints: BoxConstraints(minHeight: altezza),
            child: Stack(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Da pagare a ${formattaMese(mese)}',
                              style: testi.bodySmall,
                            ),
                          ),
                          const SizedBox(height: Spazi.xs),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: TestoSfumato(
                              formattaImporto(
                                vuota ? 0 : totale,
                                stimato: !vuota && stimato,
                              ),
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
                    ),
                    SizedBox(width: larghezzaPortafoglio + Spazi.s),
                  ],
                ),
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: 0,
                  width: larghezzaPortafoglio,
                  child: Image.asset(
                    Immagini.portafoglio,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerRight,
                    cacheWidth:
                        (larghezzaPortafoglio *
                                MediaQuery.devicePixelRatioOf(context))
                            .ceil(),
                    excludeFromSemantics: true,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
