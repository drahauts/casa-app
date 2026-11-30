import 'package:flutter/material.dart';

import '../ui/kit.dart';
import 'home_personale_page.dart';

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
  final Widget Function(VoidCallback onHome) walletBuilder;
  final Widget Function() profiloBuilder;

  @override
  State<SchermataCasa> createState() => _SchermataCasaState();
}

class _SchermataCasaState extends State<SchermataCasa> {
  LocalHistoryEntry? _ingresso;
  int _destinazione = 0;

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
      ingresso: const IngressoModulo(immagine: Immagini.portafoglio),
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
                onWallet: () => _apri(1),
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
      destinazione: widget.walletBuilder(_tornaHome),
    );
  }
}
