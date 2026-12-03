import 'package:flutter/material.dart';

import '../router/rotte.dart';
import '../ui/kit.dart';
import 'schermata_principale.dart' show RichiestaScheda;
import 'schermate/home_personale_page.dart';

/// Home, Wallet e Profilo in un solo contenitore: il Wallet usa la cronologia
/// della route principale (una `LocalHistoryEntry`), così Back torna alla Home.
/// I moduli del Wallet mantengono le route esistenti.
/// La transizione conserva controller, filtri e scroll quando si torna Home.
///
/// Con il router, [destinazione] arriva dall'indirizzo e [onDestinazione]
/// lo aggiorna: il cambio sullo schermo è immediato, l'indirizzo lo segue.
/// Senza router (anteprime, golden) [onDestinazione] è null.
class SchermataCasa extends StatefulWidget {
  const SchermataCasa({
    super.key,
    this.nome,
    this.nomeCasa,
    this.destinazione = DestinazioneCasa.home,
    this.onDestinazione,
    required this.walletBuilder,
    required this.profiloBuilder,
  });

  final String? nome;
  final String? nomeCasa;
  final DestinazioneCasa destinazione;
  final ValueChanged<DestinazioneCasa>? onDestinazione;

  /// Il Wallet. [richiesta] è la scheda chiesta dalla Home (Attività, come
  /// ponte temporaneo) oppure null per riaprire l'ultima scheda visitata.
  final Widget Function(VoidCallback onHome, RichiestaScheda? richiesta)
  walletBuilder;
  final Widget Function() profiloBuilder;

  @override
  State<SchermataCasa> createState() => _SchermataCasaState();
}

class _SchermataCasaState extends State<SchermataCasa> {
  LocalHistoryEntry? _ingresso;
  var _destinazione = DestinazioneCasa.home;
  RichiestaScheda? _richiesta;
  String _iconaIngresso = Immagini.portafoglio;

  /// L'ultima apertura è passata dal ponte Attività.
  var _dalPonte = false;

  int get _prossimoNumero => (_richiesta?.numero ?? 0) + 1;

  @override
  void initState() {
    super.initState();
    // Un indirizzo diverso dalla Home all'apertura (per esempio /wallet):
    // la cronologia si prepara dopo il primo frame.
    _seguiIndirizzo();
  }

  @override
  void didUpdateWidget(SchermataCasa vecchio) {
    super.didUpdateWidget(vecchio);
    if (widget.destinazione != vecchio.destinazione) _seguiIndirizzo();
  }

  /// L'indirizzo è cambiato da fuori (Back del browser, link): si apre o si
  /// chiude la destinazione. Dopo il frame, perché la cronologia della route
  /// non si modifica mentre si costruisce.
  void _seguiIndirizzo() {
    if (widget.destinazione == _destinazione) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.destinazione == _destinazione) return;
      switch (widget.destinazione) {
        case DestinazioneCasa.home:
          _tornaHome();
        case DestinazioneCasa.wallet:
          _iconaIngresso = Immagini.portafoglio;
          _apri(DestinazioneCasa.wallet);
        case DestinazioneCasa.profilo:
          _apri(DestinazioneCasa.profilo);
      }
    });
  }

  void _apriWallet() {
    _iconaIngresso = Immagini.portafoglio;
    // Dopo il ponte il Wallet torna alla scheda che aveva prima.
    if (_dalPonte) {
      _richiesta = RichiestaScheda.wallet(_prossimoNumero);
      _dalPonte = false;
    }
    _apri(DestinazioneCasa.wallet);
  }

  /// Ponte temporaneo: Attività vive ancora dentro il Wallet.
  void _apriAttivita() {
    _iconaIngresso = Immagini.calendario;
    _richiesta = RichiestaScheda.attivita(_prossimoNumero);
    _dalPonte = true;
    _apri(DestinazioneCasa.wallet);
  }

  void _apri(DestinazioneCasa destinazione) {
    if (_destinazione == destinazione) return;
    // Da una destinazione all'altra senza passare dalla Home (succede solo
    // seguendo l'indirizzo): una sola voce nella cronologia.
    final precedente = _ingresso;
    _ingresso = null;
    precedente?.remove();
    final ingresso = LocalHistoryEntry(
      onRemove: () {
        if (mounted && _ingresso != null) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          setState(() {
            _ingresso = null;
            _destinazione = DestinazioneCasa.home;
          });
          _avvisaIndirizzo();
        }
      },
    );
    ModalRoute.of(context)!.addLocalHistoryEntry(ingresso);
    setState(() {
      _ingresso = ingresso;
      _destinazione = destinazione;
    });
    _avvisaIndirizzo();
  }

  void _tornaHome() => _ingresso?.remove();

  /// L'indirizzo segue quello che si vede.
  void _avvisaIndirizzo() {
    if (widget.destinazione != _destinazione) {
      widget.onDestinazione?.call(_destinazione);
    }
  }

  void _inArrivo() => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text('Funzionalità in arrivo')));

  @override
  void dispose() {
    final ingresso = _ingresso;
    _ingresso = null;
    ingresso?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profilo = _destinazione == DestinazioneCasa.profilo;
    return TransizioneModulo(
      ingresso: IngressoModulo(immagine: _iconaIngresso),
      attivo: _destinazione == DestinazioneCasa.wallet,
      // Un solo contenitore per entrambe le destinazioni: sfondo e barra
      // non cambiano dimensioni né posizione quando si apre il Profilo.
      origine: SfondoCasa(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          bottomNavigationBar: SafeArea(
            top: false,
            child: BarraPersonale(
              attiva: profilo ? SchedaPersonale.profilo : SchedaPersonale.home,
              onHome: _tornaHome,
              onProfilo: () => _apri(DestinazioneCasa.profilo),
              onInArrivo: _inArrivo,
            ),
          ),
          body: IndexedStack(
            index: profilo ? 1 : 0,
            children: [
              HomePersonalePage(
                nome: widget.nome,
                nomeCasa: widget.nomeCasa,
                onWallet: _apriWallet,
                onAttivita: _apriAttivita,
              ),
              // L'avatar viene caricato solo quando si apre il Profilo.
              if (profilo) widget.profiloBuilder() else const SizedBox.shrink(),
            ],
          ),
        ),
      ),
      destinazione: widget.walletBuilder(_tornaHome, _richiesta),
    );
  }
}
