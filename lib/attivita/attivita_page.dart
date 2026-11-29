import 'package:flutter/material.dart';

import '../onboarding/widgets.dart';
import '../principale/in_arrivo.dart';
import '../ui/kit.dart';
import 'attivita.dart';
import 'attivita_controller.dart';

/// La scheda "Attività" (spec §7.5, punto 4): le attività da fare.
class AttivitaPage extends StatelessWidget {
  const AttivitaPage({
    super.key,
    required this.controller,
    required this.onApri,
    required this.onAggiungi,
  });

  final AttivitaController controller;
  final ValueChanged<Attivita> onApri;
  final VoidCallback onAggiungi;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => RefreshIndicator(
      onRefresh: controller.carica,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: paddingScheda(context),
        children: [
          Text('Attività', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: Spazi.l),
          ..._contenuto(context),
        ],
      ),
    ),
  );

  List<Widget> _contenuto(BuildContext context) {
    final aperte = controller.aperte;
    final errore = controller.errore;
    if (aperte.isEmpty && controller.caricamento) {
      return [
        for (var i = 0; i < 3; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: Spazi.s),
            child: Scheletro(altezza: Misure.areaMinima + Spazi.s * 2),
          ),
      ];
    }
    if (aperte.isEmpty && errore != null) {
      return [
        MessaggioErrore(errore),
        const SizedBox(height: Spazi.s),
        FilledButton(
          onPressed: controller.carica,
          child: const Text('Riprova'),
        ),
      ];
    }
    if (aperte.isEmpty) {
      return [
        StatoVuoto(
          icona: Icons.task_alt_rounded,
          frase: 'Nessuna attività da fare',
          azione: 'Aggiungi attività',
          onAzione: onAggiungi,
        ),
      ];
    }
    return [
      for (final attivita in aperte)
        Padding(
          padding: const EdgeInsets.only(bottom: Spazi.s),
          child: RigaAttivita(
            titolo: attivita.titolo,
            scadenza: attivita.scadenza,
            inizioMinuti: attivita.inizioMinuti,
            fineMinuti: attivita.fineMinuti,
            priorita: attivita.priorita?.etichetta,
            onTap: () => onApri(attivita),
            onFatta: () => segnaFattaConAnnulla(context, controller, attivita),
          ),
        ),
    ];
  }
}

/// Segna [attivita] come fatta e mostra "Attività fatta" con "Annulla".
/// La usano la scheda Attività e il "Da fare" della Dashboard.
Future<void> segnaFattaConAnnulla(
  BuildContext context,
  AttivitaController controller,
  Attivita attivita,
) async {
  final messaggi = ScaffoldMessenger.of(context);
  final ok = await controller.segnaFatta(attivita);
  // Occupato con un'altra casella: niente da dire (nessun messaggio vuoto).
  if (!ok && controller.errore == null) return;
  messaggi.showSnackBar(
    SnackBar(
      content: Text(ok ? 'Attività fatta' : controller.errore ?? ''),
      action: ok
          ? SnackBarAction(
              label: 'Annulla',
              onPressed: () async {
                final rimessa = await controller.annullaFatta(attivita);
                final errore = controller.errore;
                if (!rimessa && errore != null) {
                  messaggi.showSnackBar(SnackBar(content: Text(errore)));
                }
              },
            )
          : null,
      // Con un'azione Flutter la terrebbe per sempre (fix 45d5882 della Fase 3).
      persist: false,
      duration: const Duration(seconds: 6),
    ),
  );
}
