import 'package:flutter/material.dart';

import '../ui/kit.dart';
import 'schermata_principale.dart' show RichiestaScheda;
import 'schermate/home_personale_page.dart';

/// Un solo Navigator: Wallet e Profilo usano la cronologia della route
/// principale. I moduli del Wallet mantengono le route esistenti.
/// La transizione conserva controller, filtri e scroll quando si torna Home.
class SchermataCasa extends StatefulWidget {
  const SchermataCasa({
    super.key,
    this.nome,
    this.nomeCasa,
    required this.walletBuilder,
    required this.profiloBuilder,
  });

  final String? nome;
  final String? nomeCasa;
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
  int _destinazione = 0;
  RichiestaScheda? _richiesta;
  String _iconaIngresso = Immagini.portafoglio;

  /// L'ultima apertura è passata dal ponte Attività.
  var _dalPonte = false;

  int get _prossimoNumero => (_richiesta?.numero ?? 0) + 1;

  void _apriWallet() {
    _iconaIngresso = Immagini.portafoglio;
    // Dopo il ponte il Wallet torna alla scheda che aveva prima.
    if (_dalPonte) {
      _richiesta = RichiestaScheda.wallet(_prossimoNumero);
      _dalPonte = false;
    }
    _apri(1);
  }

  /// Ponte temporaneo: Attività vive ancora dentro il Wallet.
  void _apriAttivita() {
    _iconaIngresso = Immagini.calendario;
    _richiesta = RichiestaScheda.attivita(_prossimoNumero);
    _dalPonte = true;
    _apri(1);
  }

  void _apri(int destinazione) {
    if (_destinazione == destinazione) return;
    final ingresso = LocalHistoryEntry(
      onRemove: () {
        if (mounted && _ingresso != null) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          setState(() {
            _ingresso = null;
            _destinazione = 0;
          });
        }
      },
    );
    ModalRoute.of(context)!.addLocalHistoryEntry(ingresso);
    setState(() {
      _ingresso = ingresso;
      _destinazione = destinazione;
    });
  }

  void _tornaHome() => _ingresso?.remove();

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
    return TransizioneModulo(
      ingresso: IngressoModulo(immagine: _iconaIngresso),
      attivo: _destinazione == 1,
      // Un solo contenitore per entrambe le destinazioni: sfondo e barra
      // non cambiano dimensioni né posizione quando si apre il Profilo.
      origine: SfondoCasa(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          bottomNavigationBar: SafeArea(
            top: false,
            child: BarraPersonale(
              attiva: _destinazione == 2
                  ? SchedaPersonale.profilo
                  : SchedaPersonale.home,
              onHome: _tornaHome,
              onProfilo: () => _apri(2),
              onInArrivo: _inArrivo,
            ),
          ),
          body: IndexedStack(
            index: _destinazione == 2 ? 1 : 0,
            children: [
              HomePersonalePage(
                nome: widget.nome,
                nomeCasa: widget.nomeCasa,
                onWallet: _apriWallet,
                onAttivita: _apriAttivita,
              ),
              // L'avatar viene caricato solo quando si apre il Profilo.
              if (_destinazione == 2)
                widget.profiloBuilder()
              else
                const SizedBox.shrink(),
            ],
          ),
        ),
      ),
      destinazione: widget.walletBuilder(_tornaHome, _richiesta),
    );
  }
}
