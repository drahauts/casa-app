import 'package:flutter/material.dart';

import '../onboarding/widgets.dart';
import '../principale/in_arrivo.dart';
import '../ui/kit.dart';
import 'filtri_spese.dart';
import 'filtri_spese_sheet.dart';
import 'spesa.dart';
import 'spese_controller.dart';

enum _Vista { perMese, perCategoria }

/// La schermata Spese (spec §7.5, punto 3): le spese da pagare, divise per
/// mese o per categoria. Con [filtro] mostra solo quella categoria (si
/// arriva così toccando un riquadro della Dashboard).
class SpesePage extends StatefulWidget {
  const SpesePage({
    super.key,
    required this.controller,
    this.filtro,
    this.prossime = false,
    this.ingresso = 0,
    required this.onTogliFiltro,
    required this.onApri,
    required this.onAggiungi,
  });

  final SpeseController controller;
  final CategoriaSpesa? filtro;
  final bool prossime;
  final int ingresso;
  final VoidCallback onTogliFiltro;
  final ValueChanged<Spesa> onApri;
  final VoidCallback onAggiungi;

  @override
  State<SpesePage> createState() => _SpesePageState();
}

class _SpesePageState extends State<SpesePage> {
  _Vista _vista = _Vista.perMese;
  FiltriSpese _filtri = FiltriSpese();
  final _cerca = TextEditingController();
  @override
  void dispose() {
    _cerca.dispose();
    super.dispose();
  }

  final _chiusi = <String>{};
  @override
  void initState() {
    super.initState();
    _filtri.prossime = widget.prossime;
    widget.controller.caricaPagate();
  }

  @override
  void didUpdateWidget(covariant SpesePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ingresso != widget.ingresso ||
        oldWidget.prossime != widget.prossime ||
        oldWidget.filtro != widget.filtro) {
      _filtri = FiltriSpese()..prossime = widget.prossime;
      _cerca.clear();
    }
  }

  Future<void> _ricarica() async {
    await Future.wait([
      widget.controller.carica(),
      widget.controller.caricaPagate(),
    ]);
  }

  Future<void> _apriFiltri() async {
    final nuovi = await mostraFiltriSpese(context, _filtri);
    if (nuovi != null && mounted) setState(() => _filtri = nuovi);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        if (controller.tutte.isEmpty &&
            !controller.caricamento &&
            !controller.caricamentoPagate &&
            controller.errore == null &&
            controller.errorePagate == null) {
          return RefreshIndicator(
            onRefresh: _ricarica,
            child: StatoVuoto.illustrato(
              immagine: Immagini.portafoglio,
              azione: 'Nuova spesa',
              onAzione: widget.onAggiungi,
            ),
          );
        }
        return RefreshIndicator(
          onRefresh: _ricarica,
          child: ListView(
            // Si può tirare giù per ricaricare anche quando la lista è corta.
            physics: const AlwaysScrollableScrollPhysics(),
            padding: paddingScheda(context),
            children: [
              Text('Spese', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: Spazi.l),
              SegmentedButton<_Vista>(
                segments: const [
                  ButtonSegment(value: _Vista.perMese, label: Text('Per mese')),
                  ButtonSegment(
                    value: _Vista.perCategoria,
                    label: Text('Per categoria'),
                  ),
                ],
                selected: {_vista},
                showSelectedIcon: false,
                onSelectionChanged: (scelta) =>
                    setState(() => _vista = scelta.single),
              ),
              const SizedBox(height: Spazi.m),
              Row(
                children: [
                  Expanded(
                    child: SearchBar(
                      controller: _cerca,
                      hintText: 'Cerca una spesa...',
                      leading: const Icon(Icons.search_rounded),
                      onChanged: (testo) =>
                          setState(() => _filtri.testo = testo),
                    ),
                  ),
                  const SizedBox(width: Spazi.s),
                  Badge(
                    isLabelVisible: _filtri.avanzati,
                    child: IconButton.filledTonal(
                      onPressed: _apriFiltri,
                      tooltip: 'Filtri',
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
                    for (final stato in StatoFiltro.values)
                      Padding(
                        padding: const EdgeInsets.only(right: Spazi.s),
                        child: ChoiceChip(
                          avatar: switch (stato) {
                            StatoFiltro.pagate => Icon(
                              Icons.check_circle_outline,
                              color: CasaColori.of(context).successo,
                            ),
                            StatoFiltro.scadute => Icon(
                              Icons.error_outline,
                              color: CasaColori.of(context).erroreTesto,
                            ),
                            _ => null,
                          },
                          label: Text(switch (stato) {
                            StatoFiltro.tutte => 'Tutte',
                            StatoFiltro.daPagare => 'Da pagare',
                            StatoFiltro.pagate => 'Pagate',
                            StatoFiltro.scadute => 'Scadute',
                          }),
                          selected: _filtri.stato == stato,
                          onSelected: (_) =>
                              setState(() => _filtri.stato = stato),
                        ),
                      ),
                  ],
                ),
              ),
              if (_filtri.prossime)
                Align(
                  alignment: Alignment.centerLeft,
                  child: InputChip(
                    label: const Text('Entro 7 giorni e scadute'),
                    onDeleted: () => setState(() => _filtri.prossime = false),
                  ),
                ),
              if (widget.filtro case final filtro?) ...[
                const SizedBox(height: Spazi.m),
                Align(
                  alignment: Alignment.centerLeft,
                  child: InputChip(
                    avatar: IconaCategoria(filtro, dimensione: 18),
                    label: Text(filtro.etichetta),
                    // Esplicito: con Material 3 la chip non legge il colore
                    // dallo stile "a stati" del tema e il testo uscirebbe nero.
                    labelStyle: Theme.of(context).textTheme.labelMedium!
                        .copyWith(color: CasaColori.of(context).testo),
                    onDeleted: widget.onTogliFiltro,
                    deleteButtonTooltipMessage: 'Togli il filtro',
                  ),
                ),
              ],
              const SizedBox(height: Spazi.l),
              ..._contenuto(context),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _contenuto(BuildContext context) {
    final controller = widget.controller;
    final filtro = widget.filtro;
    final spese = _filtri.applica(
      controller.tutte,
      controller.oggi,
      categoria: filtro,
    );
    final errore = controller.errore ?? controller.errorePagate;

    if (controller.caricamento || controller.caricamentoPagate) {
      return [
        for (var i = 0; i < 3; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: Spazi.s),
            child: Scheletro(altezza: 64),
          ),
      ];
    }
    return [
      if (errore != null) ...[
        MessaggioErrore(errore),
        const SizedBox(height: Spazi.s),
        Center(
          child: FilledButton(
            onPressed: _ricarica,
            child: const Text('Riprova'),
          ),
        ),
        const SizedBox(height: Spazi.l),
      ],
      if (spese.isEmpty && errore == null)
        StatoVuoto(
          icona: Icons.euro_rounded,
          frase: controller.tutte.isEmpty
              ? 'Nessuna spesa presente'
              : 'Nessuna spesa corrisponde ai filtri',
          azione: controller.tutte.isEmpty
              ? 'Aggiungi spesa'
              : 'Reimposta filtri',
          onAzione: controller.tutte.isEmpty
              ? widget.onAggiungi
              : () {
                  setState(() {
                    _filtri = FiltriSpese();
                    _cerca.clear();
                  });
                  widget.onTogliFiltro();
                },
        ),
      if (_vista == _Vista.perMese)
        for (final (mese, gruppo) in _perMese(spese))
          ..._gruppo(context, formattaMeseAnno(mese), gruppo)
      else
        for (final (categoria, gruppo) in _perCategoria(spese))
          ..._gruppo(context, categoria.etichetta, gruppo),
    ];
  }

  Iterable<(DateTime, List<Spesa>)> _perMese(List<Spesa> spese) {
    final gruppi = <DateTime, List<Spesa>>{};
    for (final s in spese) {
      (gruppi[DateTime(s.scadenza.year, s.scadenza.month)] ??= []).add(s);
    }
    final mesi = gruppi.keys.toList()..sort();
    return mesi.map((mese) => (mese, gruppi[mese]!));
  }

  Iterable<(CategoriaSpesa, List<Spesa>)> _perCategoria(List<Spesa> spese) {
    final gruppi = <CategoriaSpesa, List<Spesa>>{};
    for (final s in spese) {
      (gruppi[s.categoria] ??= []).add(s);
    }
    return gruppi.entries.map((e) => (e.key, e.value));
  }

  /// Il titolo del gruppo con il suo totale, poi una riga per spesa.
  List<Widget> _gruppo(BuildContext context, String titolo, List<Spesa> spese) {
    final testi = Theme.of(context).textTheme;
    final oggi = widget.controller.oggi;
    final centesimi = spese.fold(0, (somma, s) => somma + s.centesimi);
    return [
      Padding(
        padding: const EdgeInsets.only(bottom: Spazi.s),
        child: InkWell(
          onTap: () => setState(() {
            if (!_chiusi.add(titolo)) _chiusi.remove(titolo);
          }),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: Spazi.s,
            children: [
              Icon(
                _chiusi.contains(titolo)
                    ? Icons.expand_more
                    : Icons.expand_less,
              ),
              Text(titolo, style: testi.titleMedium),
              Text(
                formattaImporto(
                  centesimi / 100,
                  stimato: spese.any((s) => s.importoStimato),
                ),
                style: testi.titleSmall,
              ),
            ],
          ),
        ),
      ),
      if (!_chiusi.contains(titolo))
        for (final s in spese)
          Padding(
            padding: const EdgeInsets.only(bottom: Spazi.s),
            child: RigaSpesa(
              categoria: s.categoria,
              titolo: s.titolo,
              importo: s.importo,
              data: s.scadenza,
              stato: s.pagata
                  ? StatoSpesa.pagata
                  : s.scadutaIl(oggi)
                  ? StatoSpesa.scaduta
                  : StatoSpesa.daPagare,
              mostraBadge: true,
              stimata: s.importoStimato,
              onTap: () => widget.onApri(s),
            ),
          ),
      const SizedBox(height: Spazi.m),
    ];
  }
}
