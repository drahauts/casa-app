import 'package:flutter/material.dart';

import '../../core/scadenze.dart';
import '../colori.dart';
import '../formati.dart';
import '../tokens.dart';

/// Icona e testo temporale, senza sfondo: il testo comunica anche l'urgenza.
class IndicazioneScadenza extends StatelessWidget {
  const IndicazioneScadenza({
    super.key,
    required this.data,
    required this.oggi,
    this.pagamento = false,
  });

  final DateTime data;
  final DateTime oggi;
  final bool pagamento;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final giorni = giorniAllaScadenza(data, oggi);
    final colore = giorni <= 0 ? c.erroreTesto : c.testoSecondario;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.schedule_rounded, size: Spazi.l, color: colore),
        const SizedBox(width: Spazi.xs),
        Flexible(
          child: Text(
            formattaScadenza(data, oggi, pagamento: pagamento),
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: colore),
          ),
        ),
      ],
    );
  }
}
