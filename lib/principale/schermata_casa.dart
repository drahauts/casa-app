import 'package:flutter/material.dart';

import '../router/rotte.dart';
import '../ui/kit.dart';
import 'schermate/home_personale_page.dart';

/// Home, Wallet, Attività e Profilo in un solo contenitore. Wallet e Attività
/// sono moduli: si aprono con l'ingresso animato e usano la cronologia della
/// route principale (una `LocalHistoryEntry`), così Back torna alla Home.
/// Restano montati dietro la Home: controller, filtri e scroll si ritrovano.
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
    required this.attivitaBuilder,
    required this.profiloBuilder,
  });

  final String? nome;
  final String? nomeCasa;
  final DestinazioneCasa destinazione;
  final ValueChanged<DestinazioneCasa>? onDestinazione;

  /// Il Wallet, costruito subito: resta pronto dietro la Home.
  final Widget Function(VoidCallback onHome) walletBuilder;

  /// Il modulo Attività, costruito alla prima apertura. [apertura] cresce a
  /// ogni apertura (vedi `ModuloAttivitaPage.apertura`).
  final Widget Function(VoidCallback onHome, int apertura) attivitaBuilder;
  final Widget Function() profiloBuilder;

  @override
  State<SchermataCasa> createState() => _SchermataCasaState();
}

class _SchermataCasaState extends State<SchermataCasa> {
  LocalHistoryEntry? _ingresso;
  var _destinazione = DestinazioneCasa.home;

  /// L'ultimo modulo aperto: resta mostrato anche mentre si torna alla Home,
  /// durante la dissolvenza.
  var _modulo = DestinazioneCasa.wallet;

  /// Quante volte si è aperto Attività (0: mai, non è ancora costruito).
  var _apertureAttivita = 0;

  bool get _nelModulo =>
      _destinazione == DestinazioneCasa.wallet ||
      _destinazione == DestinazioneCasa.attivita;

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

  /// L'indirizzo è cambiato da fuori (Back del browser, link, "Vedi tutte"
  /// nel Wallet): si apre o si chiude la destinazione. Dopo il frame, perché
  /// la cronologia della route non si modifica mentre si costruisce.
  void _seguiIndirizzo() {
    if (widget.destinazione == _destinazione) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.destinazione == _destinazione) return;
      if (widget.destinazione == DestinazioneCasa.home) {
        _tornaHome();
      } else {
        _apri(widget.destinazione);
      }
    });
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
      if (_nelModulo) _modulo = destinazione;
      if (destinazione == DestinazioneCasa.attivita) _apertureAttivita++;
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
    final attivita = _modulo == DestinazioneCasa.attivita;
    return TransizioneModulo(
      ingresso: IngressoModulo(
        immagine: attivita ? Immagini.calendario : Immagini.portafoglio,
      ),
      attivo: _nelModulo,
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
                onWallet: () => _apri(DestinazioneCasa.wallet),
                onAttivita: () => _apri(DestinazioneCasa.attivita),
              ),
              // L'avatar viene caricato solo quando si apre il Profilo.
              if (profilo) widget.profiloBuilder() else const SizedBox.shrink(),
            ],
          ),
        ),
      ),
      // Wallet e Attività restano montati insieme: si vede l'ultimo aperto.
      destinazione: IndexedStack(
        index: attivita ? 1 : 0,
        sizing: StackFit.expand,
        children: [
          widget.walletBuilder(_tornaHome),
          if (_apertureAttivita > 0)
            widget.attivitaBuilder(_tornaHome, _apertureAttivita)
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }
}
