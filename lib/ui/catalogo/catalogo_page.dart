import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../kit.dart';

/// L'app del catalogo: si avvia solo da `lib/main_catalogo.dart`, in debug.
class CatalogoApp extends StatelessWidget {
  const CatalogoApp({
    super.key,
    this.luminositaIniziale = Brightness.dark,
    this.scalaIniziale = 1.0,
  });

  final Brightness luminositaIniziale;
  final double scalaIniziale;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Catalogo di Casa',
      debugShowCheckedModeBanner: false,
      theme: temaScuro,
      locale: const Locale('it', 'IT'),
      supportedLocales: const [Locale('it', 'IT')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => CorniceCasa(child: child!),
      home: CatalogoPage(
        luminositaIniziale: luminositaIniziale,
        scalaIniziale: scalaIniziale,
      ),
    );
  }
}

/// Mostra ogni componente del kit (spec §3, §8), nel tema e con la
/// dimensione del testo scelti in alto.
class CatalogoPage extends StatefulWidget {
  const CatalogoPage({
    super.key,
    this.luminositaIniziale = Brightness.dark,
    this.scalaIniziale = 1.0,
  });

  final Brightness luminositaIniziale;
  final double scalaIniziale;

  @override
  State<CatalogoPage> createState() => _CatalogoPageState();
}

class _CatalogoPageState extends State<CatalogoPage> {
  late var _luminosita = widget.luminositaIniziale;
  late var _scala = widget.scalaIniziale;
  final _importo = TextEditingController(text: '84,00');
  var _scheda = SchedaCasa.home;
  var _attivitaFatta = false;
  var _faceId = true;
  var _variabile = false;
  var _vista = 'mese';
  var _categoria = CategoriaSpesa.luce;
  final _filtri = <String>{'Spese'};

  @override
  void dispose() {
    _importo.dispose();
    super.dispose();
  }

  void _messaggio(String testo) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(testo)));
  }

  ColoriCategoria _coloriCategoria(CategoriaSpesa categoria) {
    final palette = _luminosita == Brightness.dark
        ? coloriCategorieScuro
        : coloriCategorieChiaro;
    return palette[categoria]!;
  }

  @override
  Widget build(BuildContext context) {
    final tema = _luminosita == Brightness.dark ? temaScuro : temaChiaro;
    return Theme(
      data: tema,
      child: MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(_scala)),
        child: Scaffold(
          body: SfondoCasa(
            child: SafeArea(
              child: Column(
                children: [
                  _selettori(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(Spazi.l),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ..._base(),
                          ..._dashboard(),
                          ..._righe(),
                          ..._pulsanti(),
                          ..._campi(),
                          ..._secondarie(),
                        ],
                      ),
                    ),
                  ),
                  BarraCasa(
                    attiva: _scheda,
                    onCambia: (s) => setState(() => _scheda = s),
                    onPiu: () async {
                      final scelta = await mostraFoglioScelta(context);
                      if (scelta != null) _messaggio('Scelta: ${scelta.name}');
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _selettori() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Spazi.l, Spazi.s, Spazi.l, 0),
      child: Wrap(
        spacing: Spazi.s,
        runSpacing: Spazi.s,
        children: [
          SegmentedButton<Brightness>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: Brightness.dark, label: Text('Scuro')),
              ButtonSegment(value: Brightness.light, label: Text('Chiaro')),
            ],
            selected: {_luminosita},
            onSelectionChanged: (s) => setState(() => _luminosita = s.first),
          ),
          SegmentedButton<double>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 1.0, label: Text('1×')),
              ButtonSegment(value: 1.3, label: Text('1,3×')),
              ButtonSegment(value: 1.5, label: Text('1,5×')),
            ],
            selected: {_scala},
            onSelectionChanged: (s) => setState(() => _scala = s.first),
          ),
        ],
      ),
    );
  }

  List<Widget> _sezione(String titolo, List<Widget> figli) => [
    const SizedBox(height: Spazi.xl),
    Text(titolo.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
    const Divider(),
    for (final f in figli) ...[f, const SizedBox(height: Spazi.m)],
  ];

  List<Widget> _base() => _sezione('Base', [
    const SuperficieVetro(
      child: Text('SuperficieVetro: vetro senza sfocatura'),
    ),
    const Wrap(
      spacing: Spazi.m,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        AvatarCasa(nome: 'Danila'),
        AvatarCasa(nome: 'Danila', dimensione: Misure.avatarGrande),
      ],
    ),
    const Wrap(
      spacing: Spazi.s,
      runSpacing: Spazi.s,
      children: [
        ChipCasa('Neutra'),
        ChipCasa('Scaduta', variante: VarianteChip.errore),
        ChipCasa('Pagata', variante: VarianteChip.successo),
        ChipCasa('Stimata', variante: VarianteChip.stimata),
      ],
    ),
    const Scheletro(altezza: 64),
    StatoVuoto(
      icona: Icons.euro_rounded,
      frase: 'Nessuna spesa da pagare',
      azione: 'Aggiungi spesa',
      onAzione: () => _messaggio('Aggiungi spesa'),
    ),
    const BannerConnessione(),
  ]);

  List<Widget> _dashboard() => _sezione('Dashboard', [
    Saluto(nome: 'Danila', onImpostazioni: () => _messaggio('Impostazioni')),
    CardTotale(
      mese: DateTime(2026, 11),
      totale: 1083.9,
      stimato: true,
      scadute: 1,
      spese: 4,
      stimate: 1,
    ),
    CardTotale(mese: DateTime(2026, 11), totale: 0),
    GrigliaBento(
      figli: [
        RiquadroCategoria(
          dati: DatiRiquadroCategoria.perCategoria(
            categoria: CategoriaSpesa.condominio,
            importo: 120,
            colori: _coloriCategoria(CategoriaSpesa.condominio),
          ),
          onTap: () => _messaggio('Condominio'),
        ),
        RiquadroCategoria(
          dati: DatiRiquadroCategoria.perCategoria(
            categoria: CategoriaSpesa.affitto,
            importo: 850,
            colori: _coloriCategoria(CategoriaSpesa.affitto),
          ),
        ),
        RiquadroCategoria(
          dati: DatiRiquadroCategoria.perCategoria(
            categoria: CategoriaSpesa.luce,
            importo: 84,
            colori: _coloriCategoria(CategoriaSpesa.luce),
            stimata: true,
          ),
        ),
        RiquadroCategoria(
          dati: DatiRiquadroCategoria.perCategoria(
            categoria: CategoriaSpesa.internet,
            importo: 29.9,
            colori: _coloriCategoria(CategoriaSpesa.internet),
          ),
        ),
        for (final c in [
          CategoriaSpesa.gas,
          CategoriaSpesa.acqua,
          CategoriaSpesa.manutenzione,
          CategoriaSpesa.altro,
        ])
          RiquadroCategoria(
            dati: DatiRiquadroCategoria.perCategoria(
              categoria: c,
              importo: 45.5,
              colori: _coloriCategoria(c),
            ),
          ),
      ],
    ),
    IntestazioneSezione(
      titolo: 'In scadenza',
      azione: 'Vedi tutte',
      onAzione: () => _messaggio('Vedi tutte'),
    ),
  ]);

  List<Widget> _righe() => _sezione('Righe', [
    RigaSpesa(
      categoria: CategoriaSpesa.condominio,
      titolo: 'Condominio',
      importo: 120,
      data: DateTime(2026, 11, 25),
      stato: StatoSpesa.scaduta,
    ),
    RigaSpesa(
      categoria: CategoriaSpesa.affitto,
      titolo: 'Affitto',
      importo: 850,
      data: DateTime(2026, 12, 1),
    ),
    RigaSpesa(
      categoria: CategoriaSpesa.luce,
      titolo: 'Luce',
      importo: 84,
      data: DateTime(2026, 12, 1),
      stimata: true,
    ),
    RigaSpesa(
      categoria: CategoriaSpesa.gas,
      titolo: 'Gas',
      importo: 60,
      data: DateTime(2026, 11, 3),
      stato: StatoSpesa.pagata,
      pagataDa: 'Danila',
    ),
    IntestazioneSezione(titolo: 'Da fare', azione: '2', onAzione: () {}),
    RigaAttivita(
      titolo: 'Riparare il rubinetto',
      scadenza: DateTime(2026, 11, 30),
      fatta: _attivitaFatta,
      fattaIl: DateTime(2026, 11, 27),
      fattaDa: 'Danila',
      onFatta: () => setState(() => _attivitaFatta = true),
    ),
    RigaAttivita(
      titolo: 'Cambiare il filtro della cappa',
      fatta: true,
      fattaIl: DateTime(2026, 11, 20),
      fattaDa: 'Danila',
    ),
  ]);

  List<Widget> _pulsanti() => _sezione('Pulsanti e dialoghi', [
    FilledButton(
      onPressed: () => _messaggio('Spesa salvata'),
      child: const EtichettaPulsante(testo: 'Salva'),
    ),
    const FilledButton(
      onPressed: null,
      child: EtichettaPulsante(testo: 'Salva', occupato: true),
    ),
    const FilledButton(onPressed: null, child: Text('Disabilitato')),
    FilledButton(
      style: stileDistruttivo(context),
      onPressed: () => mostraDialogoConferma(
        context,
        titolo: 'Eliminare la spesa?',
        frase: 'Non si può annullare.',
        azione: 'Elimina',
        distruttiva: true,
      ),
      child: const Text('Elimina'),
    ),
    OutlinedButton(
      onPressed: () async {
        final data = await scegliData(
          context,
          iniziale: DateTime(2026, 11, 25),
        );
        if (data != null) _messaggio(formattaDataLunga(data));
      },
      child: const Text('Scegli una data'),
    ),
    TextButton(
      onPressed: () => mostraFoglioScelta(context),
      child: const Text('Apri il foglio di scelta'),
    ),
  ]);

  List<Widget> _campi() => _sezione('Campi e controlli', [
    TextFormField(
      initialValue: 'Casa Rossi',
      decoration: const InputDecoration(labelText: 'Nome della casa'),
    ),
    TextFormField(
      decoration: const InputDecoration(
        labelText: 'Nome della casa',
        errorText: 'Inserisci il nome della casa',
      ),
    ),
    CampoImporto(controller: _importo),
    DropdownMenu<String>(
      label: const Text('Ricorrenza'),
      initialSelection: 'mese',
      expandedInsets: EdgeInsets.zero,
      dropdownMenuEntries: const [
        DropdownMenuEntry(value: 'mai', label: 'Nessuna'),
        DropdownMenuEntry(value: 'mese', label: 'Ogni mese'),
        DropdownMenuEntry(value: 'bimestre', label: 'Ogni 2 mesi'),
        DropdownMenuEntry(value: 'anno', label: 'Ogni anno'),
      ],
    ),
    Row(
      children: [
        const Expanded(child: Text('Importo variabile')),
        Switch(
          value: _variabile,
          onChanged: (v) => setState(() => _variabile = v),
        ),
      ],
    ),
    SegmentedButton<String>(
      segments: const [
        ButtonSegment(value: 'mese', label: Text('Per mese')),
        ButtonSegment(value: 'categoria', label: Text('Per categoria')),
      ],
      selected: {_vista},
      onSelectionChanged: (s) => setState(() => _vista = s.first),
    ),
    const DefaultTabController(
      length: 2,
      child: TabBar(
        tabs: [
          Tab(text: 'Crea casa'),
          Tab(text: 'Entra con un codice'),
        ],
      ),
    ),
    Wrap(
      spacing: Spazi.s,
      runSpacing: Spazi.s,
      children: [
        for (final f in ['Spese', 'Attività', 'Luce', 'Novembre'])
          FilterChip(
            label: Text(f),
            selected: _filtri.contains(f),
            onSelected: (s) =>
                setState(() => s ? _filtri.add(f) : _filtri.remove(f)),
          ),
      ],
    ),
    const SearchBar(
      hintText: 'Cerca nello storico',
      leading: Icon(Icons.search_rounded),
    ),
  ]);

  List<Widget> _secondarie() => _sezione('Schermate secondarie', [
    IntestazioneCasa(
      titolo: 'Nuova spesa',
      onIndietro: () => _messaggio('Indietro'),
      azione: TextButton(onPressed: () {}, child: const Text('Salva')),
    ),
    const Center(child: IndicatorePassi(totale: 4, attivo: 1)),
    SelettoreCategoria(
      selezionata: _categoria,
      onScelta: (c) => setState(() => _categoria = c),
    ),
    Wrap(
      spacing: Spazi.s,
      runSpacing: Spazi.s,
      children: [
        const AnteprimaAllegato(nomeFile: 'bolletta-novembre.pdf'),
        PulsanteAggiungiAllegato(onPressed: () => _messaggio('Allegato')),
      ],
    ),
    CollegamentoSpesaAttivita(
      titolo: 'Riparare il rubinetto',
      onTap: () => _messaggio('Apri attività'),
    ),
    RigaImpostazione(
      icona: Icons.face_rounded,
      testo: 'Face ID',
      finale: Switch(
        value: _faceId,
        onChanged: (v) => setState(() => _faceId = v),
      ),
    ),
    RigaImpostazione(
      icona: Icons.home_rounded,
      testo: 'Casa',
      valore: 'Casa Rossi',
      onTap: () {},
    ),
    CardCodiceInvito(
      codice: 'ABCD2345',
      onCopia: () => _messaggio('Codice copiato'),
      onRigenera: () => _messaggio('Codice rigenerato'),
    ),
  ]);
}
