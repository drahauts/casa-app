import 'package:flutter/material.dart';

import '../dashboard/dashboard_page.dart';
import '../impostazioni/impostazioni_page.dart';
import '../onboarding/onboarding_controller.dart';
import '../spese/modifica_spesa_page.dart';
import '../spese/spesa.dart';
import '../spese/spese_controller.dart';
import '../spese/spese_page.dart';
import '../spese/spese_repository.dart';
import '../ui/kit.dart';
import 'in_arrivo.dart';

/// Lo "scheletro" dell'app dopo l'onboarding: le 4 schede e la barra in
/// basso con il + (spec §7.5).
///
/// Crea lo [SpeseController] della casa, condiviso da tutte le schede.
class SchermataPrincipale extends StatefulWidget {
  const SchermataPrincipale({
    super.key,
    required this.onboarding,
    required this.repository,
    this.adesso = DateTime.now,
  });

  final OnboardingController onboarding;
  final SpeseRepository repository;

  /// L'orologio: nei test si usa una data fissa.
  final DateTime Function() adesso;

  @override
  State<SchermataPrincipale> createState() => _SchermataPrincipaleState();
}

class _SchermataPrincipaleState extends State<SchermataPrincipale> {
  late final SpeseController _spese;
  SchedaCasa _attiva = SchedaCasa.home;

  /// La categoria scelta toccando un riquadro della Dashboard.
  CategoriaSpesa? _filtro;

  @override
  void initState() {
    super.initState();
    _spese = SpeseController(
      repository: widget.repository,
      homeId: widget.onboarding.casa!.id,
      adesso: widget.adesso,
    );
    _spese.carica();
  }

  @override
  void dispose() {
    _spese.dispose();
    super.dispose();
  }

  void _vai(SchedaCasa scheda) => setState(() => _attiva = scheda);

  Future<void> _piu() async {
    final scelta = await mostraFoglioScelta(context);
    if (!mounted || scelta == null) return;
    switch (scelta) {
      case SceltaAggiunta.spesa:
        _apriSpesa();
      case SceltaAggiunta.attivita:
        // Le attività arrivano nella Fase 4: si mostra il segnaposto.
        _vai(SchedaCasa.attivita);
    }
  }

  /// Il modulo della spesa: nuova se [spesa] è null.
  void _apriSpesa([Spesa? spesa]) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ModificaSpesaPage(controller: _spese, spesa: spesa),
      ),
    );
  }

  void _apriImpostazioni() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ImpostazioniPage(controller: widget.onboarding),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      // Il contenuto scorre sotto la barra, che galleggia.
      extendBody: true,
      body: SfondoCasa(
        child: SafeArea(
          bottom: false,
          child: IndexedStack(
            index: _attiva.index,
            children: [
              DashboardPage(
                nome: widget.onboarding.profilo?.nome ?? '',
                controller: _spese,
                onImpostazioni: _apriImpostazioni,
                onCategoria: (categoria) => setState(() {
                  _filtro = categoria;
                  _attiva = SchedaCasa.spese;
                }),
                onVediSpese: () => setState(() {
                  _filtro = null;
                  _attiva = SchedaCasa.spese;
                }),
                onApri: _apriSpesa,
              ),
              SpesePage(
                controller: _spese,
                filtro: _filtro,
                onTogliFiltro: () => setState(() => _filtro = null),
                onApri: _apriSpesa,
                onAggiungi: _apriSpesa,
              ),
              const InArrivo(scheda: SchedaCasa.attivita),
              const InArrivo(scheda: SchedaCasa.storico),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: BarraCasa(attiva: _attiva, onCambia: _vai, onPiu: _piu),
      ),
    );
  }
}
