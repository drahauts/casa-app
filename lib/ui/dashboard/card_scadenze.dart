import 'package:flutter/material.dart';

import '../base/superficie_vetro.dart';
import '../colori.dart';
import '../formati.dart';
import '../immagini.dart';
import '../tokens.dart';

class CardScadenze extends StatelessWidget {
  const CardScadenze({
    super.key,
    required this.pagamenti,
    required this.totale,
    required this.onTap,
    this.stimato = false,
  });

  final int pagamenti;
  final num totale;
  final bool stimato;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final testi = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      hint: 'Apri la sezione Spese',
      child: SuperficieVetro(
        raggio: Raggi.extra,
        sfumatura: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.vetro, Color.alphaBlend(c.bagliore1, c.vetro)],
        ),
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, vincoli) {
            final compatta =
                vincoli.maxWidth < 300 ||
                MediaQuery.textScalerOf(context).scale(1) >=
                    Misure.scalaUnaColonna;
            return Row(
              children: [
                ImmagineIcona(
                  Immagini.calendario,
                  dimensione: compatta
                      ? Misure.areaMinima
                      : Misure.avatarGrande,
                ),
                const SizedBox(width: Spazi.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Prossime scadenze', style: testi.titleMedium),
                      const SizedBox(height: Spazi.xs),
                      Text(
                        pagamenti == 0
                            ? 'Nessun pagamento entro 7 giorni'
                            : '${plurale(pagamenti, 'pagamento', 'pagamenti')} entro 7 giorni',
                        style: testi.bodySmall,
                      ),
                      if (pagamenti > 0) ...[
                        const SizedBox(height: Spazi.s),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Spazi.s,
                            vertical: Spazi.xs,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Raggi.pillola),
                            border: Border.all(color: c.vetroBordo),
                          ),
                          child: Text(
                            '${formattaImporto(totale, stimato: stimato)} da pagare',
                            style: testi.titleSmall?.copyWith(
                              color: c.primario,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: Spazi.xs),
                Icon(Icons.chevron_right_rounded, color: c.primario),
              ],
            );
          },
        ),
      ),
    );
  }
}
