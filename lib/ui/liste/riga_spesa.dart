import 'package:flutter/material.dart';

import '../../core/categoria_spesa.dart';
import '../base/superficie_vetro.dart';
import '../colori.dart';
import '../formati.dart';
import '../tokens.dart';
import 'quadratino_categoria.dart';

enum StatoSpesa { daPagare, scaduta, pagata }

/// Una spesa in una lista (spec §8.3): quadratino della categoria, titolo,
/// data o stato sotto e importo a destra.
class RigaSpesa extends StatelessWidget {
  const RigaSpesa({
    super.key,
    required this.categoria,
    required this.titolo,
    required this.importo,
    required this.data,
    this.stato = StatoSpesa.daPagare,
    this.stimata = false,
    this.mostraBadge = false,
    this.pagataDa,
    this.onTap,
  });

  final CategoriaSpesa categoria;
  final String titolo;
  final num importo;

  /// La scadenza; per una spesa pagata, il giorno del pagamento.
  final DateTime data;
  final StatoSpesa stato;
  final bool stimata;
  final bool mostraBadge;

  /// Il nome di chi ha pagato (solo per [StatoSpesa.pagata]).
  final String? pagataDa;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final testi = Theme.of(context).textTheme;
    final breve = formattaDataBreve(data);
    final Widget sotto = switch (stato) {
      StatoSpesa.daPagare => Text(
        stimata ? '$breve · stimato' : breve,
        style: testi.bodySmall,
      ),
      // "Scaduta" a parole: il rosso da solo non basta (spec §5).
      StatoSpesa.scaduta => Text(
        'Scaduta il $breve',
        style: testi.bodySmall!.copyWith(
          color: c.erroreTesto,
          fontWeight: FontWeight.w600,
        ),
      ),
      StatoSpesa.pagata => Row(
        children: [
          Icon(Icons.check_circle_rounded, size: 14, color: c.successo),
          const SizedBox(width: Spazi.xs),
          Flexible(
            child: Text(
              pagataDa == null
                  ? 'Pagata il $breve'
                  : 'Pagata il $breve da $pagataDa',
              style: testi.bodySmall,
            ),
          ),
        ],
      ),
    };
    return SuperficieVetro(
      padding: const EdgeInsets.all(Spazi.m),
      onTap: onTap,
      child: Row(
        children: [
          QuadratinoCategoria(categoria),
          const SizedBox(width: Spazi.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titolo, style: testi.bodyLarge),
                const SizedBox(height: Spazi.xs / 2),
                if (mostraBadge)
                  Wrap(
                    spacing: Spazi.s,
                    runSpacing: Spazi.xs,
                    children: [
                      Text(breve, style: testi.bodySmall),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Spazi.s,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color:
                              (stato == StatoSpesa.pagata
                                      ? c.successo
                                      : stato == StatoSpesa.scaduta
                                      ? c.errore
                                      : c.primario)
                                  .withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(switch (stato) {
                          StatoSpesa.pagata => 'Pagata',
                          StatoSpesa.scaduta => 'Scaduta',
                          StatoSpesa.daPagare => 'Da pagare',
                        }, style: testi.labelSmall),
                      ),
                    ],
                  )
                else
                  sotto,
              ],
            ),
          ),
          const SizedBox(width: Spazi.s),
          Flexible(
            child: Text(
              formattaImporto(importo, stimato: stimata),
              style: testi.titleSmall,
            ),
          ),
          if (mostraBadge) Icon(Icons.chevron_right_rounded, color: c.primario),
        ],
      ),
    );
  }
}
