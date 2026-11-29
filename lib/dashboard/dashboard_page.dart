import 'package:flutter/material.dart';

import '../attivita/attivita.dart';
import '../attivita/attivita_controller.dart';
import '../attivita/attivita_page.dart';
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
    required this.attivita,
    required this.onApriAttivita,
    required this.onVediAttivita,
    this.onAggiungiSpesa,
  });

  final String nome;
  final SpeseController controller;
  final VoidCallback onImpostazioni;

  /// Toccando un riquadro si apre la scheda Spese filtrata.
  final ValueChanged<CategoriaSpesa> onCategoria;
  final VoidCallback onVediSpese;
  final ValueChanged<Spesa> onApri;
  final AttivitaController attivita;
  final ValueChanged<Attivita> onApriAttivita;

  /// Apre la scheda Attività ("{n} ›" sopra "Da fare").
  final VoidCallback onVediAttivita;

  /// La card "+" tra le categorie apre una nuova spesa.
  final VoidCallback? onAggiungiSpesa;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      // Si ridisegna sia per le spese sia per le attività.
      listenable: Listenable.merge([controller, attivita]),
      builder: (context, _) => RefreshIndicator(
        onRefresh: _aggiorna,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: paddingScheda(context),
          children: [
            Saluto(nome: nome, onImpostazioni: onImpostazioni),
            const SizedBox(height: Spazi.l),
            ..._spese(context),
            const SizedBox(height: Spazi.xl),
            _daFare(context),
          ],
        ),
      ),
    );
  }

  Future<void> _aggiorna() async {
    await Future.wait([controller.carica(), attivita.carica()]);
  }

  /// "Da fare" (kit §8.3): al massimo 3 attività aperte.
  Widget _daFare(BuildContext context) {
    final tutte = attivita.aperte;
    final prime = tutte.take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntestazioneSezione(
          titolo: 'Da fare',
          azione: tutte.isEmpty ? null : '${tutte.length}',
          onAzione: onVediAttivita,
        ),
        const SizedBox(height: Spazi.s),
        if (tutte.isEmpty && attivita.caricamento)
          const Scheletro(altezza: Misure.areaMinima + Spazi.s * 2)
        else if (tutte.isEmpty)
          Text(
            attivita.errore ?? 'Niente da fare',
            style: Theme.of(context).textTheme.bodySmall,
          )
        else
          for (final a in prime)
            Padding(
              padding: const EdgeInsets.only(bottom: Spazi.s),
              child: RigaAttivita(
                titolo: a.titolo,
                scadenza: a.scadenza,
                inizioMinuti: a.inizioMinuti,
                fineMinuti: a.fineMinuti,
                priorita: a.priorita?.etichetta,
                onTap: () => onApriAttivita(a),
                onFatta: () => segnaFattaConAnnulla(context, attivita, a),
              ),
            ),
      ],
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
      if (riquadri.isNotEmpty || onAggiungiSpesa != null) ...[
        const SizedBox(height: Spazi.l),
        CaroselloCategorie(
          categorie: [
            for (final r in riquadri)
              DatiRiquadroCategoria.perCategoria(
                categoria: r.categoria,
                importo: r.totale,
                colori: CasaColori.of(context).categorie[r.categoria]!,
                stimata: r.stimata,
              ),
          ],
          onCategoria: onCategoria,
          onAggiungi: onAggiungiSpesa,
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
