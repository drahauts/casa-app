import 'package:flutter/material.dart';

import '../allegati/allegati_controller.dart';
import '../allegati/allegati_repository.dart';
import '../allegati/allegato.dart';
import '../allegati/sceglitore_file.dart';
import '../allegati/sezione_allegati.dart';
import '../core/validators.dart';
import '../onboarding/widgets.dart';
import '../spese/spesa.dart';
import '../spese/spese_repository.dart';
import '../ui/kit.dart';
import 'attivita.dart';
import 'attivita_controller.dart';

/// "Aggiungi / Modifica attività" (spec §7.5, punto 6). È anche il dettaglio:
/// in modifica mostra lo stato, gli allegati e (Task 9) le spese collegate.
class AttivitaFormPage extends StatefulWidget {
  const AttivitaFormPage({
    super.key,
    required this.controller,
    required this.allegati,
    required this.sceglitore,
    this.attivita,
    this.utenteId,
    this.nomiMembri = const {},
    required this.spese,
    required this.apriSpesa,
    this.apriUrl = apriUrlEsterno,
  });

  final AttivitaController controller;
  final AllegatiRepository allegati;
  final SceglitoreFile sceglitore;
  final Attivita? attivita;
  final String? utenteId;

  /// Nomi già disponibili mentre si caricano tutti i membri.
  final Map<String, String> nomiMembri;

  /// Per le spese collegate a questa attività.
  final SpeseRepository spese;

  /// Apre il modulo di una spesa, oppure una nuova collegata a questa attività.
  final Future<void> Function({Spesa? spesa, Attivita? attivitaIniziale})
  apriSpesa;
  final ApriUrl apriUrl;

  @override
  State<AttivitaFormPage> createState() => _AttivitaFormPageState();
}

class _AttivitaFormPageState extends State<AttivitaFormPage> {
  final _form = GlobalKey<FormState>();
  final _titolo = TextEditingController();
  final _descrizione = TextEditingController();
  DateTime? _scadenza;
  int? _inizioMinuti;
  int? _fineMinuti;
  bool _mostraOrari = false;
  String? _erroreOrari;
  String? _assegnataA;
  bool _soloAssegnatario = false;
  PrioritaAttivita? _priorita;
  late Map<String, String> _nomiMembri;
  bool _caricamentoMembri = false;
  bool _erroreMembri = false;

  /// Diventa non null dopo il primo salvataggio di un'attività nuova.
  Attivita? _attivita;
  late final AllegatiController _allegati;

  bool _occupato = false;
  String? _errore;

  /// Null finché non sono arrivate (o se la lettura è fallita).
  List<Spesa>? _collegate;

  @override
  void initState() {
    super.initState();
    final attivita = widget.attivita;
    _attivita = attivita;
    _titolo.text = attivita?.titolo ?? '';
    _descrizione.text = attivita?.descrizione ?? '';
    _scadenza = attivita?.scadenza;
    _inizioMinuti = attivita?.inizioMinuti;
    _fineMinuti = attivita?.fineMinuti;
    _mostraOrari = _inizioMinuti != null || _fineMinuti != null;
    _assegnataA = attivita?.assegnataA;
    _soloAssegnatario = attivita?.soloAssegnatario ?? false;
    _priorita = attivita?.priorita;
    _nomiMembri = widget.nomiMembri;
    if (widget.utenteId != null) _caricaMembri();
    _allegati = AllegatiController(
      repository: widget.allegati,
      tipo: TipoProprietario.attivita,
      proprietarioId: attivita?.id,
      accodaNuovi: true,
    )..carica();
    if (attivita != null) _leggiCollegate();
  }

  Future<void> _caricaMembri() async {
    setState(() {
      _caricamentoMembri = true;
      _erroreMembri = false;
    });
    try {
      final membri = await widget.controller.repository.nomiMembri();
      if (mounted) {
        setState(() => _nomiMembri = {...widget.nomiMembri, ...membri});
      }
    } catch (_) {
      if (mounted) setState(() => _erroreMembri = true);
    } finally {
      if (mounted) setState(() => _caricamentoMembri = false);
    }
  }

  Future<void> _leggiCollegate() async {
    final id = _attivita?.id;
    if (id == null) return;
    try {
      final spese = await widget.spese.collegateA(id);
      if (mounted) setState(() => _collegate = spese);
    } catch (_) {
      // La sezione resta vuota: non blocca il resto della pagina.
    }
  }

  Future<void> _apriSpesa({Spesa? spesa}) async {
    await widget.apriSpesa(
      spesa: spesa,
      attivitaIniziale: spesa == null ? _attivita : null,
    );
    await _leggiCollegate();
  }

  @override
  void dispose() {
    _titolo.dispose();
    _descrizione.dispose();
    _allegati.dispose();
    super.dispose();
  }

  Future<void> _scegliScadenza() async {
    final oggi = DateTime.now();
    final data = await scegliData(
      context,
      iniziale: _scadenza ?? DateTime(oggi.year, oggi.month, oggi.day),
    );
    if (mounted && data != null) setState(() => _scadenza = data);
  }

  void _togliOrari() {
    _inizioMinuti = null;
    _fineMinuti = null;
    _mostraOrari = false;
    _erroreOrari = null;
  }

  Future<void> _scegliOra({required bool inizio}) async {
    final minuti = inizio ? _inizioMinuti : _fineMinuti;
    final ora = await showTimePicker(
      context: context,
      initialTime: minuti == null
          ? TimeOfDay.now()
          : TimeOfDay(hour: minuti ~/ 60, minute: minuti % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (!mounted || ora == null) return;
    setState(() {
      final valore = ora.hour * 60 + ora.minute;
      if (inizio) {
        _inizioMinuti = valore;
      } else {
        _fineMinuti = valore;
      }
      _erroreOrari = null;
    });
  }

  /// Una richiesta alla volta; se fallisce la pagina resta aperta.
  Future<void> _esegui(Future<void> Function() azione) async {
    if (_occupato) return;
    setState(() {
      _occupato = true;
      _errore = null;
    });
    try {
      await azione();
    } finally {
      if (mounted) setState(() => _occupato = false);
    }
  }

  Future<void> _salva() async {
    if (_occupato || !_form.currentState!.validate()) return;
    final inizio = _inizioMinuti;
    final fine = _fineMinuti;
    if (inizio != null && fine != null && fine <= inizio) {
      setState(() => _erroreOrari = "La fine deve essere dopo l'inizio");
      return;
    }
    await _esegui(() async {
      final utenteId = widget.utenteId;
      // Un'attività riservata la vedono chi l'ha creata e l'assegnatario: chi
      // salva la perde solo se non è nessuno dei due (un assegnatario che la
      // passa a un altro membro).
      final creataDa = _attivita?.creataDa ?? utenteId;
      final consegnaPrivata =
          _soloAssegnatario && _assegnataA != utenteId && creataDa != utenteId;
      if (consegnaPrivata && _allegati.inAttesa.isNotEmpty) {
        // I file in attesa si caricano mentre l'attività è riservata a chi
        // la sta salvando. Dopo la consegna non potrà più aprirli.
        if (_attivita?.soloAssegnatario != true) {
          final bozza = await _salvaDati(assegnataA: utenteId, riservata: true);
          if (bozza == null) return;
          _attivita = bozza.visibile;
        }
        if (!await _allegati.collegaA(_attivita!.id)) return;
      }

      final salvata = await _salvaDati(
        assegnataA: _assegnataA,
        riservata: _soloAssegnatario,
      );
      if (salvata == null) return;
      // Se il caricamento fallisce, il prossimo "Salva" aggiorna la stessa
      // attività. Una consegna privata può restituire solo la ricevuta (id).
      _attivita = salvata.visibile;
      if (_allegati.inAttesa.isNotEmpty &&
          !await _allegati.collegaA(salvata.id)) {
        return;
      }
      _chiudi('Attività salvata');
    });
  }

  Future<SalvataggioAttivita?> _salvaDati({
    required String? assegnataA,
    required bool riservata,
  }) async {
    final descrizione = _descrizione.text.trim();
    final esito = await widget.controller.salva(
      id: _attivita?.id,
      titolo: _titolo.text.trim(),
      descrizione: descrizione.isEmpty ? null : descrizione,
      scadenza: _scadenza,
      assegnataA: assegnataA,
      soloAssegnatario: riservata,
      priorita: _priorita,
      inizioMinuti: _inizioMinuti,
      fineMinuti: _fineMinuti,
    );
    if (esito == null) _errore = widget.controller.errore;
    return esito;
  }

  Future<void> _cambiaStato({required bool fatta}) async {
    final attivita = _attivita!;
    await _esegui(() async {
      final ok = fatta
          ? await widget.controller.segnaFatta(attivita)
          : await widget.controller.riapri(attivita);
      if (!ok) {
        _errore = widget.controller.errore;
        return;
      }
      _chiudi(fatta ? 'Attività fatta' : 'Attività di nuovo da fare');
    });
  }

  Future<void> _elimina() async {
    if (_occupato) return;
    final conferma = await mostraDialogoConferma(
      context,
      titolo: "Eliminare l'attività?",
      frase: 'Verranno eliminati anche i suoi allegati.',
      azione: 'Elimina',
      distruttiva: true,
      illustrazione: Immagini.cestino,
    );
    if (!conferma || !mounted) return;
    await _esegui(() async {
      if (await widget.controller.elimina(_attivita!)) {
        _chiudi('Attività eliminata');
      } else {
        _errore = widget.controller.errore;
      }
    });
  }

  /// Chiude la pagina (solo se è ancora in cima) e mostra [messaggio] sotto.
  void _chiudi(String messaggio) {
    if (!mounted) return;
    final messaggi = ScaffoldMessenger.of(context);
    if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.of(context).pop();
    messaggi.showSnackBar(SnackBar(content: Text(messaggio)));
  }

  String _fattaDa(Attivita attivita) {
    final quando = 'Fatta il ${formattaDataLunga(attivita.fattaIl!)}';
    final nome = _nomiMembri[attivita.fattaDa];
    return nome == null ? quando : '$quando da $nome';
  }

  /// Chi vedrà l'attività riservata: chi l'ha creata e l'assegnatario.
  /// "Solo io", "Solo io e Marco" oppure, se chi modifica non è nessuno dei
  /// due, "Solo Anna e Marco".
  String _etichettaRiservata(String utenteId, String assegnataA) {
    final creataDa = _attivita?.creataDa ?? utenteId;
    String nome(String id) => _nomiMembri[id] ?? 'un membro';
    if (creataDa == assegnataA) {
      return creataDa == utenteId ? 'Solo io' : 'Solo ${nome(creataDa)}';
    }
    if (creataDa == utenteId) return 'Solo io e ${nome(assegnataA)}';
    if (assegnataA == utenteId) return 'Solo io e ${nome(creataDa)}';
    return 'Solo ${nome(creataDa)} e ${nome(assegnataA)}';
  }

  Widget _sezioneAssegnazione(String utenteId) {
    final membri = Map.of(_nomiMembri)..remove(utenteId);
    final assegnataA = _assegnataA;
    if (assegnataA != null && assegnataA != utenteId) {
      membri.putIfAbsent(assegnataA, () => 'Membro della casa');
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MenuAttivita<String>(
          key: const Key('attivita-assegnatario'),
          valore: assegnataA ?? '',
          etichetta: 'Assegna a',
          opzioni: {'': 'Nessuno', utenteId: 'Me', ...membri},
          onChanged: _occupato
              ? null
              : (id) => setState(() {
                  _assegnataA = id == '' ? null : id;
                  // Senza assegnatario l'attività è sempre di tutta la casa.
                  _soloAssegnatario = _assegnataA != null && _soloAssegnatario;
                }),
        ),
        if (_caricamentoMembri) const LinearProgressIndicator(),
        if (_erroreMembri)
          TextButton(
            onPressed: _occupato ? null : _caricaMembri,
            child: const Text('Riprova a caricare i membri'),
          ),
        const SizedBox(height: Spazi.s),
        if (assegnataA != null)
          _MenuAttivita<bool>(
            key: const Key('attivita-visibilita'),
            valore: _soloAssegnatario,
            etichetta: 'Chi può vederla',
            opzioni: {
              false: 'Tutta la casa',
              true: _etichettaRiservata(utenteId, assegnataA),
            },
            onChanged: _occupato
                ? null
                : (valore) => setState(() => _soloAssegnatario = valore),
          )
        else
          const Text('Visibile a tutta la casa'),
      ],
    );
  }

  Widget _campoOrario({required bool inizio}) {
    final valore = inizio ? _inizioMinuti : _fineMinuti;
    final etichetta = inizio ? 'Inizio' : 'Fine';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton(
          onPressed: _occupato ? null : () => _scegliOra(inizio: inizio),
          child: Text(
            valore == null ? etichetta : '$etichetta ${formattaOra(valore)}',
          ),
        ),
        if (valore != null)
          IconButton(
            tooltip: 'Togli orario di ${etichetta.toLowerCase()}',
            onPressed: _occupato
                ? null
                : () => setState(() {
                    if (inizio) {
                      _inizioMinuti = null;
                    } else {
                      _fineMinuti = null;
                    }
                    _erroreOrari = null;
                  }),
            icon: const Icon(Icons.close_rounded),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final testi = Theme.of(context).textTheme;
    final attivita = _attivita;
    final scadenza = _scadenza;
    final utenteId = widget.utenteId;
    return PopScope(
      canPop: !_occupato,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SfondoCasa(
          child: SafeArea(
            child: Form(
              key: _form,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Spazi.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    IntestazioneCasa(
                      titolo: attivita == null ? 'Nuova attività' : 'Attività',
                      onIndietro: () => Navigator.of(context).maybePop(),
                      azione: attivita == null
                          ? null
                          : PulsanteCerchio(
                              key: const Key('attivita-elimina'),
                              icona: Icons.delete_outline_rounded,
                              etichetta: 'Elimina attività',
                              colore: c.erroreTesto,
                              onPressed: _occupato ? null : _elimina,
                            ),
                    ),
                    const SizedBox(height: Spazi.xl),
                    TextFormField(
                      key: const Key('attivita-titolo'),
                      controller: _titolo,
                      decoration: const InputDecoration(labelText: 'Titolo'),
                      textCapitalization: TextCapitalization.sentences,
                      maxLength: lunghezzaMassimaTitoloAttivita,
                      validator: validaTitoloAttivita,
                    ),
                    const SizedBox(height: Spazi.m),
                    TextFormField(
                      key: const Key('attivita-descrizione'),
                      controller: _descrizione,
                      decoration: const InputDecoration(
                        labelText: 'Descrizione (facoltativa)',
                      ),
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 2,
                      maxLines: 5,
                      maxLength: lunghezzaMassimaDescrizioneAttivita,
                      validator: validaDescrizione,
                    ),
                    const SizedBox(height: Spazi.l),
                    if (utenteId != null) ...[
                      _sezioneAssegnazione(utenteId),
                      const SizedBox(height: Spazi.l),
                    ],
                    Text('Priorità (facoltativa)', style: testi.labelMedium),
                    const SizedBox(height: Spazi.s),
                    Wrap(
                      spacing: Spazi.s,
                      children: [
                        for (final priorita in PrioritaAttivita.values)
                          ChoiceChip(
                            label: Text(priorita.etichetta),
                            selected: priorita == _priorita,
                            onSelected: _occupato
                                ? null
                                : (scelta) => setState(
                                    () => _priorita = scelta ? priorita : null,
                                  ),
                          ),
                      ],
                    ),
                    const SizedBox(height: Spazi.l),
                    Text('Data', style: testi.labelMedium),
                    const SizedBox(height: Spazi.s),
                    RigaImpostazione(
                      icona: Icons.event_rounded,
                      immagine: Immagini.calendario,
                      testo: scadenza == null
                          ? 'Nessuna'
                          : formattaDataLunga(scadenza),
                      onTap: _occupato ? null : _scegliScadenza,
                    ),
                    if (scadenza != null)
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          if (!_mostraOrari)
                            TextButton.icon(
                              onPressed: _occupato
                                  ? null
                                  : () => setState(() => _mostraOrari = true),
                              icon: const Icon(Icons.add_rounded),
                              label: const Text('Aggiungi orario'),
                            ),
                          TextButton(
                            onPressed: _occupato
                                ? null
                                : () => setState(() {
                                    _scadenza = null;
                                    _togliOrari();
                                  }),
                            child: const Text('Togli data'),
                          ),
                        ],
                      ),
                    if (scadenza != null && _mostraOrari) ...[
                      Wrap(
                        spacing: Spazi.s,
                        runSpacing: Spazi.s,
                        children: [
                          _campoOrario(inizio: true),
                          _campoOrario(inizio: false),
                        ],
                      ),
                      if (_erroreOrari != null) MessaggioErrore(_erroreOrari),
                    ],
                    const SizedBox(height: Spazi.l),
                    SezioneAllegati(
                      controller: _allegati,
                      sceglitore: widget.sceglitore,
                      apriUrl: widget.apriUrl,
                    ),
                    if (attivita != null && !attivita.soloAssegnatario) ...[
                      const SizedBox(height: Spazi.l),
                      Text('Spese collegate', style: testi.titleMedium),
                      const SizedBox(height: Spazi.s),
                      for (final spesa in _collegate ?? const <Spesa>[])
                        Padding(
                          padding: const EdgeInsets.only(bottom: Spazi.s),
                          child: CollegamentoSpesaAttivita(
                            titolo:
                                '${spesa.titolo} · '
                                '${formattaImporto(spesa.importo, stimato: spesa.importoStimato)}',
                            onTap: () => _apriSpesa(spesa: spesa),
                          ),
                        ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: _occupato || _soloAssegnatario
                              ? null
                              : () => _apriSpesa(),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Aggiungi spesa collegata'),
                        ),
                      ),
                    ],
                    if (attivita != null && attivita.fatta) ...[
                      const SizedBox(height: Spazi.l),
                      Text(
                        _fattaDa(attivita),
                        style: testi.bodyMedium!.copyWith(color: c.successo),
                      ),
                    ],
                    const SizedBox(height: Spazi.l),
                    MessaggioErrore(_errore),
                    const SizedBox(height: Spazi.s),
                    FilledButton(
                      key: const Key('attivita-salva'),
                      onPressed: _occupato ? null : _salva,
                      child: EtichettaPulsante(
                        testo: 'Salva',
                        occupato: _occupato,
                      ),
                    ),
                    if (attivita != null) ...[
                      const SizedBox(height: Spazi.m),
                      OutlinedButton.icon(
                        onPressed: _occupato
                            ? null
                            : () => _cambiaStato(fatta: !attivita.fatta),
                        icon: Icon(
                          attivita.fatta
                              ? Icons.undo_rounded
                              : Icons.check_circle_outline_rounded,
                        ),
                        label: Text(
                          attivita.fatta
                              ? 'Segna come da fare'
                              : 'Segna come fatta',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuAttivita<T extends Object> extends StatelessWidget {
  const _MenuAttivita({
    super.key,
    required this.etichetta,
    required this.valore,
    required this.opzioni,
    required this.onChanged,
  });

  final String etichetta;
  final T valore;
  final Map<T, String> opzioni;
  final ValueChanged<T>? onChanged;

  Future<void> _apri(BuildContext context, MenuController controller) async {
    final focus = FocusManager.instance.primaryFocus;
    if (focus?.context?.findAncestorWidgetOfExactType<EditableText>() != null) {
      focus?.unfocus();
    }
    final scorrimento = Scrollable.maybeOf(context)?.position;
    // L'ancora chiude il menu se il modulo scorre, anche per mostrare il cursore.
    do {
      await WidgetsBinding.instance.endOfFrame;
    } while (context.mounted &&
        (scorrimento?.isScrollingNotifier.value ?? false));
    if (context.mounted && !controller.isOpen) controller.open();
  }

  @override
  Widget build(BuildContext context) {
    final colori = CasaColori.of(context);
    final testo = Theme.of(context).textTheme.bodyMedium;
    final menu = DropdownMenuTheme.of(context).menuStyle ?? const MenuStyle();
    final abilitato = onChanged != null;
    return LayoutBuilder(
      builder: (context, vincoli) => MenuAnchor(
        alignmentOffset: const Offset(0, Spazi.xs),
        crossAxisUnconstrained: false,
        style: menu.copyWith(
          alignment: AlignmentDirectional.bottomStart,
          elevation: const WidgetStatePropertyAll(0),
          side: WidgetStatePropertyAll(BorderSide(color: colori.primario)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(vertical: Spazi.xs),
          ),
          minimumSize: WidgetStatePropertyAll(Size(vincoli.maxWidth, 0)),
          maximumSize: WidgetStatePropertyAll(
            Size(vincoli.maxWidth, Misure.areaMinima * 4 + Spazi.s),
          ),
        ),
        menuChildren: [
          for (final opzione in opzioni.entries)
            MenuItemButton(
              style: const ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size(0, Misure.areaMinima)),
              ),
              trailingIcon: opzione.key == valore
                  ? Icon(Icons.check_rounded, color: colori.primario, size: 20)
                  : null,
              onPressed: abilitato ? () => onChanged!(opzione.key) : null,
              child: Text(
                opzione.value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        builder: (context, controller, _) => Semantics(
          button: true,
          enabled: abilitato,
          expanded: controller.isOpen,
          child: InkWell(
            borderRadius: BorderRadius.circular(Raggi.medio),
            onTap: !abilitato
                ? null
                : () {
                    if (controller.isOpen) {
                      controller.close();
                    } else {
                      _apri(context, controller);
                    }
                  },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: Misure.areaMinima),
              child: InputDecorator(
                isFocused: controller.isOpen,
                decoration: InputDecoration(
                  labelText: etichetta,
                  enabled: abilitato,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: Spazi.l,
                    vertical: Spazi.s,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        opzioni[valore]!,
                        style: testo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: Spazi.s),
                    Icon(
                      controller.isOpen
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: colori.testoSecondario,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
