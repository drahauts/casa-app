import 'package:flutter/material.dart';

import '../onboarding/widgets.dart';
import '../principale/in_arrivo.dart';
import '../ui/kit.dart';
import 'calcoli.dart';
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
    required this.onTogliFiltro,
    required this.onApri,
    required this.onAggiungi,
  });

  final SpeseController controller;
  final CategoriaSpesa? filtro;
  final VoidCallback onTogliFiltro;
  final ValueChanged<Spesa> onApri;
  final VoidCallback onAggiungi;

  @override
  State<SpesePage> createState() => _SpesePageState();
}

class _SpesePageState extends State<SpesePage> {
  _Vista _vista = _Vista.perMese;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => RefreshIndicator(
        onRefresh: widget.controller.carica,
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
      ),
    );
  }

  List<Widget> _contenuto(BuildContext context) {
    final controller = widget.controller;
    final filtro = widget.filtro;
    final spese = filtro == null
        ? controller.spese
        : controller.spese.where((s) => s.categoria == filtro).toList();
    final errore = controller.errore;

    if (controller.caricamento) {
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
            onPressed: controller.carica,
            child: const Text('Riprova'),
          ),
        ),
        const SizedBox(height: Spazi.l),
      ],
      if (spese.isEmpty && errore == null)
        StatoVuoto(
          icona: Icons.euro_rounded,
          frase: filtro == null
              ? 'Nessuna spesa da pagare'
              : 'Nessuna spesa di ${filtro.etichetta} da pagare',
          azione: 'Aggiungi spesa',
          onAzione: widget.onAggiungi,
        ),
      if (_vista == _Vista.perMese)
        for (final (mese, gruppo) in perMese(spese))
          ..._gruppo(context, formattaMeseAnno(mese), gruppo)
      else
        for (final (categoria, gruppo) in perCategoria(spese))
          ..._gruppo(context, categoria.etichetta, gruppo),
    ];
  }

  /// Il titolo del gruppo con il suo totale, poi una riga per spesa.
  List<Widget> _gruppo(BuildContext context, String titolo, List<Spesa> spese) {
    final testi = Theme.of(context).textTheme;
    final oggi = widget.controller.oggi;
    final centesimi = spese.fold(0, (somma, s) => somma + s.centesimi);
    return [
      Padding(
        padding: const EdgeInsets.only(bottom: Spazi.s),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: Spazi.s,
          children: [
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
      for (final s in spese)
        Padding(
          padding: const EdgeInsets.only(bottom: Spazi.s),
          child: RigaSpesa(
            categoria: s.categoria,
            titolo: s.titolo,
            importo: s.importo,
            data: s.scadenza,
            stato: s.scadutaIl(oggi) ? StatoSpesa.scaduta : StatoSpesa.daPagare,
            stimata: s.importoStimato,
            onTap: () => widget.onApri(s),
          ),
        ),
      const SizedBox(height: Spazi.m),
    ];
  }
}
