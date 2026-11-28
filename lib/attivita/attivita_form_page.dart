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
    this.nomiMembri = const {},
    required this.spese,
    required this.apriSpesa,
    this.apriUrl = apriUrlEsterno,
  });

  final AttivitaController controller;
  final AllegatiRepository allegati;
  final SceglitoreFile sceglitore;
  final Attivita? attivita;

  /// id dell'utente → nome, per "Fatta il … da …".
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
    _allegati = AllegatiController(
      repository: widget.allegati,
      tipo: TipoProprietario.attivita,
      proprietarioId: attivita?.id,
    )..carica();
    if (attivita != null) _leggiCollegate();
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
    if (data != null) setState(() => _scadenza = data);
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
    final descrizione = _descrizione.text.trim();
    await _esegui(() async {
      final salvata = await widget.controller.salva(
        id: _attivita?.id,
        titolo: _titolo.text.trim(),
        descrizione: descrizione.isEmpty ? null : descrizione,
        scadenza: _scadenza,
      );
      if (salvata == null) {
        _errore = widget.controller.errore;
        return;
      }
      // Da qui in poi la pagina è in modifica: un nuovo "Salva" aggiorna
      // la stessa attività invece di crearne un'altra.
      _attivita = salvata;
      if (_allegati.inAttesa.isNotEmpty &&
          !await _allegati.collegaA(salvata.id)) {
        return;
      }
      _chiudi('Attività salvata');
    });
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
    final nome = widget.nomiMembri[attivita.fattaDa];
    return nome == null ? quando : '$quando da $nome';
  }

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final testi = Theme.of(context).textTheme;
    final attivita = _attivita;
    final scadenza = _scadenza;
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
                          : IconButton(
                              onPressed: _occupato ? null : _elimina,
                              tooltip: 'Elimina attività',
                              icon: const Icon(Icons.delete_outline_rounded),
                            ),
                    ),
                    const SizedBox(height: Spazi.xl),
                    TextFormField(
                      key: const Key('attivita-titolo'),
                      controller: _titolo,
                      decoration: const InputDecoration(labelText: 'Titolo'),
                      textCapitalization: TextCapitalization.sentences,
                      maxLength: 100,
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
                      maxLength: 1000,
                      validator: validaDescrizione,
                    ),
                    const SizedBox(height: Spazi.l),
                    Text('Scadenza', style: testi.labelMedium),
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
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _occupato
                              ? null
                              : () => setState(() => _scadenza = null),
                          child: const Text('Togli'),
                        ),
                      ),
                    const SizedBox(height: Spazi.l),
                    SezioneAllegati(
                      controller: _allegati,
                      sceglitore: widget.sceglitore,
                      apriUrl: widget.apriUrl,
                    ),
                    if (attivita != null) ...[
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
                          onPressed: _occupato ? null : () => _apriSpesa(),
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
