import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../attivita/attivita.dart';
import '../attivita/attivita_repository.dart';
import '../core/orologio.dart';
import '../dashboard/dashboard_page.dart';
import '../sessione/sessione.dart';
import '../spese/spesa.dart';
import '../spese/spese_page.dart';
import '../spese/spese_repository.dart';
import '../storico/storico_controller.dart';
import '../storico/storico_page.dart';
import '../storico/voce_storico.dart';
import '../ui/kit.dart';
import 'moduli_casa.dart';

/// Il Wallet: le schede Home (la Dashboard), Spese e Storico e la barra in
/// basso con il + (spec §7.5), raggiungibile dalla Home personale. Le attività
/// hanno il loro modulo (spec 2026-12-03-attivita-modulo).
///
/// Spese e attività della Casa [homeId] arrivano dai provider di
/// `moduli_casa.dart`, condivisi con il modulo Attività.
class SchermataPrincipale extends ConsumerStatefulWidget {
  const SchermataPrincipale({
    super.key,
    required this.homeId,
    this.onHome,
    required this.onAttivita,
  });

  /// La Casa attiva.
  final String homeId;
  final VoidCallback? onHome;

  /// "Vedi tutte" sotto le attività della Dashboard: apre il modulo Attività.
  final VoidCallback onAttivita;

  @override
  ConsumerState<SchermataPrincipale> createState() =>
      _SchermataPrincipaleState();
}

class _SchermataPrincipaleState extends ConsumerState<SchermataPrincipale> {
  late final StoricoController _storico;
  SchedaCasa _attiva = SchedaCasa.home;

  /// La categoria scelta toccando un riquadro della Dashboard.
  CategoriaSpesa? _filtro;
  bool _prossime = false;
  int _ingressoSpese = 0;

  @override
  void initState() {
    super.initState();
    // Lo Storico si legge quando si apre la sua scheda.
    _storico = StoricoController(
      spese: ref.read(speseRepositoryProvider),
      attivita: ref.read(attivitaRepositoryProvider),
      oggi: ref.read(adessoProvider),
    );
  }

  @override
  void dispose() {
    _storico.dispose();
    super.dispose();
  }

  void _vai(SchedaCasa scheda) => setState(() {
    _attiva = scheda;
    if (scheda == SchedaCasa.storico) _storico.carica();
  });

  /// Dallo Storico si apre il modulo dell'elemento; al ritorno si rilegge,
  /// perché lì si può riaprire un'attività o annullare un pagamento.
  Future<void> _apriDalloStorico(VoceStorico voce) async {
    switch (voce) {
      case VoceSpesa(:final spesa):
        await _apriSpesa(spesa: spesa);
      case VoceAttivita(:final attivita):
        await _apriAttivita(attivita);
    }
    await _storico.carica();
  }

  Future<void> _apriAttivita([Attivita? attivita]) =>
      apriAttivita(context, ref, widget.homeId, attivita);

  Future<void> _apriSpesa({Spesa? spesa}) =>
      apriSpesa(context, ref, widget.homeId, spesa: spesa);

  @override
  Widget build(BuildContext context) {
    // Restano in vita finché il Wallet è montato (anche dietro la Home).
    final spese = ref.watch(speseCasaProvider(widget.homeId));
    final attivita = ref.watch(attivitaCasaProvider(widget.homeId));
    return Scaffold(
      backgroundColor: Colors.transparent,
      // Il contenuto scorre sotto la barra, che galleggia.
      extendBody: true,
      body: SfondoCasa(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              if (widget.onHome != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Spazi.l),
                  child: Row(
                    children: [
                      PulsanteCerchio(
                        icona: Icons.arrow_back_rounded,
                        etichetta: 'Torna alla Home personale',
                        onPressed: widget.onHome,
                      ),
                      const SizedBox(width: Spazi.s),
                      Text(
                        'Wallet',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: IndexedStack(
                  index: _attiva.index,
                  children: [
                    DashboardPage(
                      nome:
                          ref.watch(sessioneCorrenteProvider).profilo?.nome ??
                          '',
                      controller: spese,
                      onCategoria: (categoria) => setState(() {
                        _ingressoSpese++;
                        _filtro = categoria;
                        _prossime = false;
                        _attiva = SchedaCasa.spese;
                      }),
                      onVediSpese: () => setState(() {
                        _ingressoSpese++;
                        _prossime = true;
                        _filtro = null;
                        _attiva = SchedaCasa.spese;
                      }),
                      onApri: (spesa) => _apriSpesa(spesa: spesa),
                      attivita: attivita,
                      onApriAttivita: _apriAttivita,
                      onVediAttivita: widget.onAttivita,
                      onAggiungiSpesa: () => _apriSpesa(),
                    ),
                    SpesePage(
                      controller: spese,
                      filtro: _filtro,
                      prossime: _prossime,
                      ingresso: _ingressoSpese,
                      onTogliFiltro: () => setState(() => _filtro = null),
                      onApri: (spesa) => _apriSpesa(spesa: spesa),
                      onAggiungi: () => _apriSpesa(),
                    ),
                    StoricoPage(
                      controller: _storico,
                      onApri: _apriDalloStorico,
                      nomiMembri: nomiMembri(ref),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        // Il + del Wallet aggiunge solo spese.
        child: BarraCasa(
          attiva: _attiva,
          onCambia: _vai,
          onPiu: () => _apriSpesa(),
        ),
      ),
    );
  }
}
