import 'package:flutter/material.dart';

import '../onboarding/widgets.dart';
import '../principale/in_arrivo.dart';
import '../ui/kit.dart';
import 'storico_controller.dart';
import 'voce_storico.dart';

/// La scheda "Storico" (spec §7.5, punto 5): spese pagate e attività fatte,
/// con ricerca per testo e filtri per tipo, categoria e periodo.
class StoricoPage extends StatefulWidget {
  const StoricoPage({
    super.key,
    required this.controller,
    required this.onApri,
    this.nomiMembri = const {},
  });

  final StoricoController controller;
  final ValueChanged<VoceStorico> onApri;

  /// id dell'utente → nome, per "Pagata da …" e "Fatta da …".
  final Map<String, String> nomiMembri;

  @override
  State<StoricoPage> createState() => _StoricoPageState();
}

class _StoricoPageState extends State<StoricoPage> {
  final _cerca = TextEditingController();

  StoricoController get _controller => widget.controller;
  FiltriStorico get _filtri => _controller.filtri;

  @override
  void dispose() {
    _cerca.dispose();
    super.dispose();
  }

  void _cambia(FiltriStorico filtri) => _controller.cambiaFiltri(filtri);

  void _togliFiltri() {
    _cerca.clear();
    _cambia(const FiltriStorico());
  }

  Set<T> _scambia<T>(Set<T> insieme, T valore) => insieme.contains(valore)
      ? ({...insieme}..remove(valore))
      : {...insieme, valore};

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => RefreshIndicator(
      onRefresh: _controller.carica,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: paddingScheda(context),
        children: [
          Text('Storico', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: Spazi.l),
          SearchBar(
            key: const Key('storico-cerca'),
            controller: _cerca,
            hintText: 'Cerca nello storico',
            leading: const Icon(Icons.search_rounded),
            onChanged: (testo) => _cambia(_filtri.copyWith(testo: testo)),
          ),
          const SizedBox(height: Spazi.m),
          _fila([
            for (final tipo in TipoVoce.values)
              FilterChip(
                label: Text(tipo.etichetta),
                selected: _filtri.tipi.contains(tipo),
                onSelected: (_) => _cambia(
                  _filtri.copyWith(tipi: _scambia(_filtri.tipi, tipo)),
                ),
              ),
            for (final categoria in CategoriaSpesa.values)
              FilterChip(
                avatar: Icon(categoria.icona),
                label: Text(categoria.etichetta),
                selected: _filtri.categorie.contains(categoria),
                onSelected: (_) => _cambia(
                  _filtri.copyWith(
                    categorie: _scambia(_filtri.categorie, categoria),
                  ),
                ),
              ),
          ]),
          const SizedBox(height: Spazi.s),
          _fila([
            for (final periodo in PeriodoStorico.values)
              FilterChip(
                label: Text(periodo.etichetta),
                selected: _filtri.periodo == periodo,
                // Un periodo si sceglie; toccando quello scelto si torna a "Tutto".
                onSelected: (_) => _cambia(
                  _filtri.copyWith(
                    periodo: _filtri.periodo == periodo
                        ? PeriodoStorico.tutto
                        : periodo,
                  ),
                ),
              ),
          ]),
          const SizedBox(height: Spazi.l),
          ..._contenuto(context),
        ],
      ),
    ),
  );

  /// Una fila di chip che scorre in orizzontale (non va mai a capo, anche
  /// con il testo grande).
  Widget _fila(List<Widget> chip) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [
        for (final (i, c) in chip.indexed) ...[
          if (i > 0) const SizedBox(width: Spazi.s),
          c,
        ],
      ],
    ),
  );

  List<Widget> _contenuto(BuildContext context) {
    final controller = _controller;
    final errore = controller.errore;
    if (controller.vuoto && controller.caricamento) {
      return [
        for (var i = 0; i < 3; i++)
          const Padding(
            padding: EdgeInsets.only(bottom: Spazi.s),
            child: Scheletro(altezza: Misure.areaMinima + Spazi.s * 2),
          ),
      ];
    }
    if (controller.vuoto && errore != null) {
      return [
        MessaggioErrore(errore),
        const SizedBox(height: Spazi.s),
        FilledButton(
          onPressed: controller.carica,
          child: const Text('Riprova'),
        ),
      ];
    }
    if (controller.vuoto) {
      return const [
        StatoVuoto(
          icona: Icons.history_rounded,
          frase: 'Lo storico è vuoto: qui trovi le spese pagate e le attività fatte.',
        ),
      ];
    }
    final risultati = controller.risultati;
    if (risultati.isEmpty) {
      return [
        StatoVuoto(
          icona: Icons.search_off_rounded,
          frase: 'Nessun risultato',
          azione: 'Togli i filtri',
          onAzione: _togliFiltri,
        ),
      ];
    }
    final righe = <Widget>[];
    String? mese;
    for (final voce in risultati) {
      final questo = formattaMeseAnno(voce.quando);
      if (questo != mese) {
        if (mese != null) righe.add(const SizedBox(height: Spazi.m));
        righe
          ..add(IntestazioneSezione(titolo: questo))
          ..add(const SizedBox(height: Spazi.s));
        mese = questo;
      }
      righe.add(
        Padding(
          padding: const EdgeInsets.only(bottom: Spazi.s),
          child: _riga(voce),
        ),
      );
    }
    return righe;
  }

  Widget _riga(VoceStorico voce) => switch (voce) {
    VoceSpesa(:final spesa) => RigaSpesa(
      categoria: spesa.categoria,
      titolo: spesa.titolo,
      importo: spesa.importo,
      data: spesa.pagataIl!,
      stato: StatoSpesa.pagata,
      stimata: spesa.importoStimato,
      pagataDa: widget.nomiMembri[spesa.pagataDa],
      onTap: () => widget.onApri(voce),
    ),
    VoceAttivita(:final attivita) => RigaAttivita(
      titolo: attivita.titolo,
      priorita: attivita.priorita?.etichetta,
      fatta: true,
      fattaIl: attivita.fattaIl,
      fattaDa: widget.nomiMembri[attivita.fattaDa],
      onTap: () => widget.onApri(voce),
    ),
  };
}
