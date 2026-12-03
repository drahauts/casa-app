import 'package:flutter/material.dart';

import '../allegati/allegati_repository.dart';
import '../allegati/sceglitore_file.dart';
import '../attivita/attivita.dart';
import '../attivita/attivita_controller.dart';
import '../attivita/attivita_form_page.dart';
import '../attivita/attivita_page.dart';
import '../attivita/attivita_repository.dart';
import '../dashboard/dashboard_page.dart';
import '../onboarding/onboarding_controller.dart';
import '../spese/modifica_spesa_page.dart';
import '../spese/spesa.dart';
import '../spese/spese_controller.dart';
import '../spese/spese_page.dart';
import '../spese/spese_repository.dart';
import '../storico/storico_controller.dart';
import '../storico/storico_page.dart';
import '../storico/voce_storico.dart';
import '../ui/kit.dart';

/// Una richiesta della Home al Wallet. Il [numero] cambia a ogni richiesta:
/// così la stessa richiesta si può ripetere.
///
/// - [RichiestaScheda.attivita]: il ponte temporaneo, apre la scheda Attività.
/// - [RichiestaScheda.wallet]: si torna al Wallet dopo il ponte, sulla scheda
///   che c'era prima.
@immutable
class RichiestaScheda {
  const RichiestaScheda.attivita(this.numero) : attivita = true;
  const RichiestaScheda.wallet(this.numero) : attivita = false;

  final bool attivita;
  final int numero;

  @override
  bool operator ==(Object other) =>
      other is RichiestaScheda &&
      other.attivita == attivita &&
      other.numero == numero;

  @override
  int get hashCode => Object.hash(attivita, numero);
}

/// Il Wallet: l'esperienza originale con le 4 schede e la barra in basso
/// con il + (spec §7.5), raggiungibile dalla Home personale.
///
/// Crea lo [SpeseController] e l'[AttivitaController] della casa, condivisi
/// da tutte le schede.
class SchermataPrincipale extends StatefulWidget {
  const SchermataPrincipale({
    super.key,
    required this.onboarding,
    required this.repository,
    required this.attivita,
    required this.allegati,
    this.spesePrecaricate,
    this.attivitaPrecaricate,
    this.sceglitore,
    this.adesso = DateTime.now,
    this.onHome,
    this.richiesta,
  });

  final OnboardingController onboarding;
  final SpeseRepository repository;
  final AttivitaRepository attivita;
  final AllegatiRepository allegati;
  final SpeseController? spesePrecaricate;
  final AttivitaController? attivitaPrecaricate;

  /// Fotocamera, galleria e PDF; nei test un finto.
  final SceglitoreFile? sceglitore;

  /// L'orologio: nei test si usa una data fissa.
  final DateTime Function() adesso;
  final VoidCallback? onHome;

  /// La scheda da mostrare all'apertura (o quando la richiesta cambia).
  /// Null: resta la scheda dell'ultima visita.
  final RichiestaScheda? richiesta;

  @override
  State<SchermataPrincipale> createState() => _SchermataPrincipaleState();
}

class _SchermataPrincipaleState extends State<SchermataPrincipale> {
  late final SpeseController _spese;
  late final AttivitaController _attivita;
  late final StoricoController _storico;
  late final SceglitoreFile _sceglitore =
      widget.sceglitore ?? SceglitoreFileReale();
  SchedaCasa _attiva = SchedaCasa.home;

  /// La categoria scelta toccando un riquadro della Dashboard.
  CategoriaSpesa? _filtro;
  bool _prossime = false;
  int _ingressoSpese = 0;
  var _attivitaVisitata = false;

  /// Ponte Attività: la scheda che c'era prima di entrare dal ponte, da
  /// ritrovare quando si torna dal Wallet. [_nelPonte] si spegne appena si
  /// cambia scheda a mano.
  SchedaCasa _primaDelPonte = SchedaCasa.home;
  var _nelPonte = false;

  @override
  void initState() {
    super.initState();
    _spese =
        widget.spesePrecaricate ??
        SpeseController(
          repository: widget.repository,
          homeId: widget.onboarding.casa!.id,
          adesso: widget.adesso,
        );
    if (widget.spesePrecaricate == null) _spese.carica();
    _attivita =
        widget.attivitaPrecaricate ??
        AttivitaController(
          repository: widget.attivita,
          allegati: widget.allegati,
        );
    if (widget.attivitaPrecaricate == null) _attivita.carica();
    // Lo Storico si legge quando si apre la sua scheda.
    _storico = StoricoController(
      spese: widget.repository,
      attivita: widget.attivita,
      oggi: widget.adesso,
    );
    final richiesta = widget.richiesta;
    if (richiesta != null) _applica(richiesta);
  }

  @override
  void didUpdateWidget(SchermataPrincipale vecchio) {
    super.didUpdateWidget(vecchio);
    final richiesta = widget.richiesta;
    if (richiesta != null && richiesta != vecchio.richiesta) {
      setState(() => _applica(richiesta));
    }
  }

  void _applica(RichiestaScheda richiesta) {
    if (richiesta.attivita) {
      if (!_nelPonte) _primaDelPonte = _attiva;
      _nelPonte = true;
      _mostra(SchedaCasa.attivita);
    } else if (_nelPonte) {
      _nelPonte = false;
      _mostra(_primaDelPonte);
    }
  }

  @override
  void dispose() {
    _spese.dispose();
    _attivita.dispose();
    _storico.dispose();
    super.dispose();
  }

  /// Cambio di scheda a mano: da qui in poi vale l'ultima scheda visitata.
  void _vai(SchedaCasa scheda) => setState(() {
    _nelPonte = false;
    _mostra(scheda);
  });

  void _mostra(SchedaCasa scheda) {
    _attiva = scheda;
    // Aprendo la scheda si rilegge: l'altra persona può aver cambiato qualcosa.
    if (scheda == SchedaCasa.attivita && _attivitaVisitata) {
      _attivita.carica();
    }
    if (scheda == SchedaCasa.attivita) _attivitaVisitata = true;
    if (scheda == SchedaCasa.storico) _storico.carica();
  }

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

  Future<void> _piu() async {
    final scelta = await mostraFoglioScelta(context);
    if (!mounted || scelta == null) return;
    switch (scelta) {
      case SceltaAggiunta.spesa:
        _apriSpesa();
      case SceltaAggiunta.attivita:
        _apriAttivita();
    }
  }

  /// Il modulo dell'attività: nuova se [attivita] è null.
  Future<void> _apriAttivita([Attivita? attivita]) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AttivitaFormPage(
          controller: _attivita,
          allegati: widget.allegati,
          sceglitore: _sceglitore,
          attivita: attivita,
          utenteId: widget.onboarding.profilo?.id,
          nomiMembri: _nomiMembri,
          spese: widget.repository,
          apriSpesa: _apriSpesa,
        ),
      ),
    );
  }

  /// Per "Fatta da …": per ora si conosce solo il nome di chi usa l'app
  /// (la lista dei membri arriva con la casa condivisa, Fase 7).
  Map<String, String> get _nomiMembri {
    final profilo = widget.onboarding.profilo;
    return profilo == null ? const {} : {profilo.id: profilo.nome};
  }

  /// Il modulo della spesa: nuova se [spesa] è null. Si aspetta la chiusura,
  /// così chi la apre (per esempio un'attività) può rileggere i dati.
  Future<void> _apriSpesa({Spesa? spesa, Attivita? attivitaIniziale}) {
    return Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ModificaSpesaPage(
          controller: _spese,
          spesa: spesa,
          attivitaIniziale: attivitaIniziale,
          attivita: widget.attivita,
          allegati: widget.allegati,
          sceglitore: _sceglitore,
          apriAttivita: _apriAttivita,
        ),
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
                      nome: widget.onboarding.profilo?.nome ?? '',
                      controller: _spese,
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
                      attivita: _attivita,
                      onApriAttivita: _apriAttivita,
                      onVediAttivita: () => _vai(SchedaCasa.attivita),
                      onAggiungiSpesa: () => _apriSpesa(),
                    ),
                    SpesePage(
                      controller: _spese,
                      filtro: _filtro,
                      prossime: _prossime,
                      ingresso: _ingressoSpese,
                      onTogliFiltro: () => setState(() => _filtro = null),
                      onApri: (spesa) => _apriSpesa(spesa: spesa),
                      onAggiungi: () => _apriSpesa(),
                    ),
                    AttivitaPage(
                      controller: _attivita,
                      onApri: _apriAttivita,
                      onAggiungi: _apriAttivita,
                    ),
                    StoricoPage(
                      controller: _storico,
                      onApri: _apriDalloStorico,
                      nomiMembri: _nomiMembri,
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
        child: BarraCasa(attiva: _attiva, onCambia: _vai, onPiu: _piu),
      ),
    );
  }
}
