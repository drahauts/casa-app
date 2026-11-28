import 'package:flutter/material.dart';

import '../onboarding/widgets.dart';
import '../principale/in_arrivo.dart';
import '../spese/calcoli.dart';
import '../spese/spesa.dart';
import '../spese/spese_controller.dart';
import '../ui/kit.dart';

/// La Dashboard (spec §7.5, punto 2; kit §8.2–8.3): il totale da pagare nel
/// mese, i riquadri delle categorie, le spese in scadenza e "Da fare".
class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.nome,
    required this.controller,
    required this.onImpostazioni,
    required this.onCategoria,
    required this.onVediSpese,
    required this.onApri,
  });

  final String nome;
  final SpeseController controller;
  final VoidCallback onImpostazioni;

  /// Toccando un riquadro si apre la scheda Spese filtrata.
  final ValueChanged<CategoriaSpesa> onCategoria;
  final VoidCallback onVediSpese;
  final ValueChanged<Spesa> onApri;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => RefreshIndicator(
        onRefresh: controller.carica,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: paddingScheda(context),
          children: [
            Saluto(nome: nome, onImpostazioni: onImpostazioni),
            const SizedBox(height: Spazi.l),
            ..._spese(context),
            const SizedBox(height: Spazi.xl),
            // Le attività arrivano nella Fase 4.
            const IntestazioneSezione(titolo: 'Da fare'),
            const StatoVuoto(icona: Icons.task_alt_rounded, frase: 'In arrivo'),
          ],
        ),
      ),
    );
  }

  List<Widget> _spese(BuildContext context) {
    final errore = controller.errore;
    // Il primo caricamento: riquadri "fantasma" della stessa forma.
    if (controller.caricamento) {
      return const [
        Scheletro(altezza: 150, raggio: Raggi.extra),
        SizedBox(height: Spazi.l),
        GrigliaBento(
          figli: [
            Scheletro(altezza: 120, raggio: Raggi.grande),
            Scheletro(altezza: 120, raggio: Raggi.grande),
          ],
        ),
      ];
    }
    // Senza dati non si mostra un totale falso ("0,00 €"): solo l'errore.
    if (errore != null && controller.spese.isEmpty) {
      return [
        MessaggioErrore(errore),
        const SizedBox(height: Spazi.s),
        Center(
          child: FilledButton(
            onPressed: controller.carica,
            child: const Text('Riprova'),
          ),
        ),
      ];
    }

    final oggi = controller.oggi;
    final totale = riepilogoMese(controller.spese, oggi);
    final riquadri = riquadriDelMese(controller.spese, oggi);
    final prossime = inScadenza(controller.spese);
    return [
      if (errore != null) ...[
        MessaggioErrore(errore),
        const SizedBox(height: Spazi.s),
      ],
      CardTotale(
        mese: oggi,
        totale: totale.totale,
        stimato: totale.stimato,
        scadute: totale.scadute,
        spese: totale.spese,
        stimate: totale.stimate,
      ),
      if (riquadri.isNotEmpty) ...[
        const SizedBox(height: Spazi.l),
        GrigliaBento(
          figli: [
            for (final r in riquadri)
              RiquadroCategoria(
                categoria: r.categoria,
                totale: r.totale,
                spese: r.spese,
                stimata: r.stimata,
                scaduta: r.scaduta,
                onTap: () => onCategoria(r.categoria),
              ),
          ],
        ),
      ],
      const SizedBox(height: Spazi.xl),
      IntestazioneSezione(
        titolo: 'In scadenza',
        azione: 'Vedi tutte',
        onAzione: onVediSpese,
      ),
      const SizedBox(height: Spazi.s),
      if (prossime.isEmpty)
        Text(
          'Nessuna spesa in scadenza',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      for (final s in prossime)
        Padding(
          padding: const EdgeInsets.only(bottom: Spazi.s),
          child: RigaSpesa(
            categoria: s.categoria,
            titolo: s.titolo,
            importo: s.importo,
            data: s.scadenza,
            stato: s.scadutaIl(oggi) ? StatoSpesa.scaduta : StatoSpesa.daPagare,
            stimata: s.importoStimato,
            onTap: () => onApri(s),
          ),
        ),
    ];
  }
}
