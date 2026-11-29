import 'package:flutter/material.dart';

import '../base/superficie_vetro.dart';
import '../colori.dart';
import '../formati.dart';
import '../tokens.dart';
import '../base/indicazione_scadenza.dart';

/// Un'attività in una lista (spec §8.3): casella a sinistra, titolo e la
/// scadenza sotto. Toccando la casella si segna come fatta; toccando il
/// resto della riga si apre il dettaglio.
class RigaAttivita extends StatelessWidget {
  const RigaAttivita({
    super.key,
    required this.titolo,
    this.scadenza,
    this.inizioMinuti,
    this.fineMinuti,
    this.priorita,
    this.fatta = false,
    this.fattaIl,
    this.fattaDa,
    this.onFatta,
    this.onTap,
    this.oggi,
  });

  final String titolo;
  final DateTime? scadenza;
  final int? inizioMinuti;
  final int? fineMinuti;
  final String? priorita;
  final bool fatta;
  final DateTime? fattaIl;
  final String? fattaDa;
  final VoidCallback? onFatta;
  final VoidCallback? onTap;

  /// Nella dashboard usa la variante compatta con data relativa.
  final DateTime? oggi;

  String? get _sotto {
    final fattaIl = this.fattaIl;
    if (fatta && fattaIl != null) {
      final quando = 'Fatta il ${formattaDataBreve(fattaIl)}';
      return fattaDa == null ? quando : '$quando da $fattaDa';
    }
    final scadenza = this.scadenza;
    if (scadenza == null) return null;
    final data = formattaDataBreve(scadenza);
    final inizio = inizioMinuti;
    final fine = fineMinuti;
    if (inizio != null && fine != null) {
      return '$data · ${formattaOra(inizio)}–${formattaOra(fine)}';
    }
    if (inizio != null) return '$data · dalle ${formattaOra(inizio)}';
    if (fine != null) return '$data · entro le ${formattaOra(fine)}';
    return data;
  }

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final testi = Theme.of(context).textTheme;
    final sotto = _sotto;
    final priorita = this.priorita;
    final durata = Movimento.durata(context, Movimento.breve);
    return SuperficieVetro(
      padding: const EdgeInsets.fromLTRB(Spazi.xs, Spazi.xs, Spazi.m, Spazi.xs),
      onTap: onTap,
      child: Row(
        children: [
          // Un nodo a sé: la casella non si fonde con il resto della riga.
          Semantics(
            container: true,
            label: 'Segna come fatta: $titolo',
            checked: fatta,
            button: true,
            enabled: !fatta,
            child: InkResponse(
              key: const Key('casella-attivita'),
              onTap: fatta ? null : onFatta,
              radius: Misure.areaMinima / 2,
              excludeFromSemantics: true,
              child: SizedBox.square(
                dimension: Misure.areaMinima,
                child: Center(
                  child: AnimatedContainer(
                    duration: durata,
                    curve: Movimento.curva,
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: fatta ? c.successo : null,
                      borderRadius: BorderRadius.circular(
                        oggi == null ? Raggi.casella : Raggi.pillola,
                      ),
                      border: Border.all(
                        color: fatta ? c.successo : c.testoSecondario,
                        width: 2,
                      ),
                    ),
                    child: AnimatedOpacity(
                      duration: durata,
                      opacity: fatta ? 1 : 0,
                      child: Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: c.sfondo,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: Spazi.xs),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Spazi.s),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titolo, style: testi.bodyLarge),
                  if (oggi != null && scadenza != null) ...[
                    const SizedBox(height: Spazi.xs / 2),
                    IndicazioneScadenza(data: scadenza!, oggi: oggi!),
                  ] else if (sotto != null) ...[
                    const SizedBox(height: Spazi.xs / 2),
                    Text(sotto, style: testi.bodySmall),
                  ],
                  if (priorita != null)
                    Chip(
                      label: Text(
                        priorita,
                        semanticsLabel: 'Priorità $priorita',
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ),
          ),
          if (oggi != null && onTap != null)
            Icon(Icons.chevron_right_rounded, color: c.primario),
        ],
      ),
    );
  }
}
