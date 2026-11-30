import 'package:flutter/material.dart';

import '../onboarding/widgets.dart';
import '../principale/in_arrivo.dart';
import '../ui/kit.dart';
import 'attivita.dart';
import 'attivita_controller.dart';
import 'filtri_attivita.dart';
import 'filtri_attivita_sheet.dart';
import 'carosello_attivita.dart';
import 'stato_vuoto_attivita.dart';

class AttivitaPage extends StatefulWidget {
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
  State<AttivitaPage> createState() => _AttivitaPageState();
}

class _AttivitaPageState extends State<AttivitaPage> {
  bool _completate = false;
  FiltriAttivita _filtri = FiltriAttivita();
  final _cerca = TextEditingController();
  int _versione = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.controller.caricaCompletate();
    });
  }

  @override
  void dispose() {
    _cerca.dispose();
    super.dispose();
  }

  Future<void> _ricarica() => Future.wait([
    widget.controller.carica(),
    widget.controller.caricaCompletate(),
  ]);
  void _cambia(VoidCallback azione) => setState(() {
    azione();
    _versione++;
  });
  void _reimposta() => _cambia(() {
    _filtri = FiltriAttivita();
    _cerca.clear();
  });
  Future<void> _avanzati() async {
    final filtri = await mostraFiltriAttivita(context, _filtri);
    if (filtri != null && mounted) _cambia(() => _filtri = filtri);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final controller = widget.controller;
      final nessunElemento =
          controller.aperte.isEmpty && controller.completate.isEmpty;
      final base = _completate ? controller.completate : controller.aperte;
      final lista = _filtri.applica(base, controller.oggi);
      final caricamentoVista = _completate
          ? controller.caricamentoCompletate
          : controller.caricamento;
      final caricamento =
          caricamentoVista ||
          (nessunElemento &&
              (controller.caricamento ||
                  controller.caricamentoCompletate ||
                  (!controller.completateCaricate &&
                      controller.erroreCompletate == null)));
      final erroreVista = _completate
          ? controller.erroreCompletate
          : controller.errore;
      final errore =
          erroreVista ??
          (nessunElemento
              ? controller.errore ?? controller.erroreCompletate
              : null);
      if (nessunElemento &&
          !caricamento &&
          errore == null &&
          !controller.occupato) {
        return RefreshIndicator(
          onRefresh: _ricarica,
          child: StatoVuoto.illustrato(
            immagine: Immagini.calendario,
            azione: 'Nuova attività',
            onAzione: widget.onAggiungi,
          ),
        );
      }
      return RefreshIndicator(
        onRefresh: _ricarica,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: paddingScheda(context),
          children: [
            Text('Attività', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: Spazi.l),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Da fare')),
                ButtonSegment(value: true, label: Text('Completate')),
              ],
              selected: {_completate},
              showSelectedIcon: false,
              onSelectionChanged: (s) => _cambia(() => _completate = s.single),
            ),
            const SizedBox(height: Spazi.m),
            Row(
              children: [
                Expanded(
                  child: SearchBar(
                    controller: _cerca,
                    hintText: "Cerca un'attività...",
                    leading: const Icon(Icons.search_rounded),
                    onChanged: (testo) => _cambia(() => _filtri.testo = testo),
                  ),
                ),
                const SizedBox(width: Spazi.s),
                Badge(
                  isLabelVisible: _filtri.avanzati,
                  child: IconButton.filledTonal(
                    onPressed: _avanzati,
                    tooltip: 'Filtri attività',
                    icon: const Icon(Icons.tune_rounded),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spazi.m),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final periodo in PeriodoAttivita.values)
                    Padding(
                      padding: const EdgeInsets.only(right: Spazi.s),
                      child: ChoiceChip(
                        label: Text(periodo.etichetta),
                        selected: _filtri.periodo == periodo,
                        onSelected: (_) =>
                            _cambia(() => _filtri.periodo = periodo),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: Spazi.l),
            if (errore != null && base.isEmpty) ...[
              MessaggioErrore(errore),
              TextButton(onPressed: _ricarica, child: const Text('Riprova')),
              const SizedBox(height: Spazi.s),
            ],
            if (caricamento && base.isEmpty)
              for (var i = 0; i < 3; i++)
                const Padding(
                  padding: EdgeInsets.only(bottom: Spazi.m),
                  child: Scheletro(altezza: Misure.areaMinima + Spazi.l * 2),
                )
            else if (lista.isEmpty && (errore == null || base.isNotEmpty))
              StatoVuotoAttivita(
                completate: _completate,
                nessunaCreata:
                    controller.completateCaricate &&
                    controller.aperte.isEmpty &&
                    controller.completate.isEmpty,
                filtrato: _filtri.attivi,
                onAggiungi: widget.onAggiungi,
                onReimposta: _reimposta,
              )
            else if (lista.isNotEmpty) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _completate ? 'Completate' : 'Da fare',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    plurale(lista.length, 'attività', 'attività'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
              const SizedBox(height: Spazi.m),
              CaroselloAttivita(
                key: ValueKey((
                  _versione,
                  Object.hashAll(lista.map((a) => a.id)),
                )),
                attivita: lista,
                oggi: controller.oggi,
                occupato: controller.occupato,
                onApri: widget.onApri,
                onCompleta: (a) => segnaFattaConAnnulla(context, controller, a),
              ),
            ],
          ],
        ),
      );
    },
  );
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
