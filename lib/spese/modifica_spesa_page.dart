import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../core/validators.dart';
import '../onboarding/widgets.dart';
import '../ui/kit.dart';
import 'spesa.dart';
import 'spese_controller.dart';

/// "Aggiungi / Modifica spesa" (spec §7.5, punto 6).
///
/// Con [spesa] null è una spesa nuova; altrimenti si modifica quella, e ci
/// sono anche "Segna come pagata" ed "Elimina" (il cestino in alto).
/// Ricorrenza e allegati arriveranno nelle Fasi 5 e 4.
class ModificaSpesaPage extends StatefulWidget {
  const ModificaSpesaPage({super.key, required this.controller, this.spesa});

  final SpeseController controller;
  final Spesa? spesa;

  @override
  State<ModificaSpesaPage> createState() => _ModificaSpesaPageState();
}

class _ModificaSpesaPageState extends State<ModificaSpesaPage> {
  final _form = GlobalKey<FormState>();
  final _titolo = TextEditingController();
  final _importo = TextEditingController();
  final _note = TextEditingController();
  CategoriaSpesa? _categoria;
  late DateTime _scadenza;
  bool _variabile = false;

  /// Una richiesta alla volta: mentre è in corso i pulsanti sono spenti.
  bool _occupato = false;
  String? _errore;
  bool _mancaCategoria = false;

  bool get _modifica => widget.spesa != null;

  @override
  void initState() {
    super.initState();
    final spesa = widget.spesa;
    if (spesa == null) {
      final oggi = widget.controller.oggi;
      _scadenza = DateTime(oggi.year, oggi.month, oggi.day);
      return;
    }
    _titolo.text = spesa.titolo;
    // "84,50": come lo scriverebbe l'utente, e leggiImporto lo rilegge.
    _importo.text = spesa.importo.toStringAsFixed(2).replaceAll('.', ',');
    _note.text = spesa.note ?? '';
    _categoria = spesa.categoria;
    _scadenza = spesa.scadenza;
    _variabile = spesa.importoVariabile;
  }

  @override
  void dispose() {
    _titolo.dispose();
    _importo.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _scegliScadenza() async {
    final data = await scegliData(context, iniziale: _scadenza);
    if (data != null) setState(() => _scadenza = data);
  }

  /// Esegue [azione] una volta sola; se fallisce, la schermata resta aperta
  /// con i dati scritti e mostra il messaggio.
  Future<void> _esegui(Future<void> Function() azione) async {
    if (_occupato) return;
    setState(() {
      _occupato = true;
      _errore = null;
    });
    try {
      await azione();
    } on AppException catch (e) {
      if (mounted) setState(() => _errore = e.messaggio);
    } catch (_) {
      if (mounted) setState(() => _errore = AppException.generico.messaggio);
    } finally {
      if (mounted) setState(() => _occupato = false);
    }
  }

  Future<void> _salva() async {
    if (_occupato) return;
    final valido = _form.currentState!.validate();
    setState(() => _mancaCategoria = _categoria == null);
    if (!valido || _categoria == null) return;
    final bozza = BozzaSpesa(
      titolo: _titolo.text,
      importo: leggiImporto(_importo.text)!,
      categoria: _categoria!,
      scadenza: _scadenza,
      importoVariabile: _variabile,
      note: _note.text,
    );
    await _esegui(() async {
      final spesa = widget.spesa;
      if (spesa == null) {
        await widget.controller.crea(bozza);
      } else {
        await widget.controller.modifica(spesa, bozza);
      }
      _chiudi('Spesa salvata');
    });
  }

  Future<void> _segnaPagata() {
    final navigatore = Navigator.of(context);
    return _esegui(() async {
      final pagata = await widget.controller.segnaPagata(widget.spesa!);
      _chiudi(
        'Spesa pagata',
        azione: SnackBarAction(
          label: 'Annulla',
          // Il modulo è già chiuso: il dialogo si apre dal navigatore.
          onPressed: () => _annullaPagamento(navigatore.context, pagata),
        ),
      );
    });
  }

  /// Spec §7.4: annullare il "pagata" chiede sempre conferma.
  Future<void> _annullaPagamento(BuildContext context, Spesa pagata) async {
    final messaggi = ScaffoldMessenger.of(context);
    final conferma = await mostraDialogoConferma(
      context,
      titolo: 'Annullare il pagamento?',
      frase: 'La spesa torna tra quelle da pagare.',
      azione: 'Annulla pagamento',
    );
    if (!conferma) return;
    try {
      await widget.controller.annullaPagata(pagata);
    } on AppException catch (e) {
      messaggi.showSnackBar(SnackBar(content: Text(e.messaggio)));
    }
  }

  Future<void> _elimina() async {
    if (_occupato) return;
    final spesa = widget.spesa!;
    final conferma = await mostraDialogoConferma(
      context,
      titolo: 'Eliminare la spesa?',
      frase: '«${spesa.titolo}» verrà cancellata per sempre.',
      azione: 'Elimina',
      distruttiva: true,
    );
    if (!conferma || !mounted) return;
    await _esegui(() async {
      await widget.controller.elimina(spesa);
      _chiudi('Spesa eliminata');
    });
  }

  /// Chiude il modulo e mostra [messaggio] nella schermata sotto.
  ///
  /// Si chiude solo se il modulo è ancora in cima: altrimenti `pop` toglierebbe
  /// la schermata sotto.
  void _chiudi(String messaggio, {SnackBarAction? azione}) {
    if (!mounted) return;
    final messaggi = ScaffoldMessenger.of(context);
    if (ModalRoute.of(context)?.isCurrent ?? false) Navigator.of(context).pop();
    messaggi.showSnackBar(
      SnackBar(
        content: Text(messaggio),
        action: azione,
        // Con un'azione Flutter la terrebbe per sempre, e le SnackBar dopo
        // resterebbero in coda dietro di lei.
        persist: false,
        duration: const Duration(seconds: 6),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final testi = Theme.of(context).textTheme;
    // Mentre una richiesta è in corso non si torna indietro: alla fine il
    // modulo si chiude da solo (o mostra l'errore).
    return PopScope(
      canPop: !_occupato,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SfondoCasa(
          child: SafeArea(
            child: Form(
              key: _form,
              // Non ListView: costruisce solo i campi visibili, e Form.validate
              // salterebbe quelli fuori schermo.
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Spazi.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    IntestazioneCasa(
                      titolo: _modifica ? 'Modifica spesa' : 'Nuova spesa',
                      // Mentre è occupato, PopScope blocca il ritorno.
                      onIndietro: () => Navigator.of(context).maybePop(),
                      azione: _modifica
                          ? IconButton(
                              onPressed: _occupato ? null : _elimina,
                              tooltip: 'Elimina',
                              icon: const Icon(Icons.delete_outline_rounded),
                            )
                          : null,
                    ),
                    const SizedBox(height: Spazi.xl),
                    TextFormField(
                      controller: _titolo,
                      decoration: const InputDecoration(labelText: 'Titolo'),
                      textCapitalization: TextCapitalization.sentences,
                      maxLength: lunghezzaMassimaTitolo,
                      validator: validaTitolo,
                    ),
                    const SizedBox(height: Spazi.m),
                    CampoImporto(
                      controller: _importo,
                      validator: validaImporto,
                    ),
                    const SizedBox(height: Spazi.l),
                    Text('Categoria', style: testi.labelMedium),
                    const SizedBox(height: Spazi.s),
                    SelettoreCategoria(
                      selezionata: _categoria,
                      onScelta: (categoria) => setState(() {
                        _categoria = categoria;
                        _mancaCategoria = false;
                      }),
                    ),
                    if (_mancaCategoria) ...[
                      const SizedBox(height: Spazi.xs),
                      Text(
                        'Scegli una categoria',
                        style: testi.bodySmall!.copyWith(color: c.erroreTesto),
                      ),
                    ],
                    const SizedBox(height: Spazi.l),
                    Text('Scadenza', style: testi.labelMedium),
                    const SizedBox(height: Spazi.s),
                    RigaImpostazione(
                      icona: Icons.event_rounded,
                      testo: formattaDataLunga(_scadenza),
                      onTap: _occupato ? null : _scegliScadenza,
                    ),
                    const SizedBox(height: Spazi.m),
                    SuperficieVetro(
                      padding: EdgeInsets.zero,
                      // Material proprio: l'effetto del tocco si vede sopra il vetro.
                      child: Material(
                        type: MaterialType.transparency,
                        child: SwitchListTile(
                          value: _variabile,
                          onChanged: (v) => setState(() => _variabile = v),
                          title: Text(
                            'Importo variabile',
                            style: testi.bodyLarge,
                          ),
                          subtitle: Text(
                            'Per esempio la luce: cambia ogni volta',
                            style: testi.bodySmall,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: Spazi.m),
                    TextFormField(
                      controller: _note,
                      decoration: const InputDecoration(
                        labelText: 'Note (facoltative)',
                      ),
                      minLines: 1,
                      maxLines: 4,
                      maxLength: lunghezzaMassimaNote,
                      validator: validaNote,
                    ),
                    const SizedBox(height: Spazi.l),
                    MessaggioErrore(_errore),
                    const SizedBox(height: Spazi.s),
                    FilledButton(
                      onPressed: _occupato ? null : _salva,
                      child: EtichettaPulsante(
                        testo: 'Salva',
                        occupato: _occupato,
                      ),
                    ),
                    if (_modifica) ...[
                      const SizedBox(height: Spazi.m),
                      OutlinedButton.icon(
                        onPressed: _occupato ? null : _segnaPagata,
                        icon: const Icon(Icons.check_circle_outline_rounded),
                        label: const Text('Segna come pagata'),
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
