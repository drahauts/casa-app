import 'package:flutter/material.dart';

import '../ui/kit.dart';
import 'home_personale_page.dart';

/// Un solo Navigator: Wallet e Profilo usano la cronologia della route
/// principale. I moduli del Wallet mantengono le route esistenti.
/// L'IndexedStack conserva controller, filtri e scroll quando si torna Home.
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
  final Widget Function(Widget navigazione) profiloBuilder;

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

  @override
  void dispose() {
    final ingresso = _ingresso;
    _ingresso = null;
    ingresso?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: _destinazione,
      children: [
        HomePersonalePage(
          nome: widget.nome,
          nomeCasa: widget.nomeCasa,
          onWallet: () => _apri(1),
          onHome: _tornaHome,
          onProfilo: () => _apri(2),
        ),
        widget.walletBuilder(_tornaHome),
        // Il Profilo carica l'avatar soltanto quando viene aperto.
        if (_destinazione == 2)
          widget.profiloBuilder(
            BarraPersonale(
              attiva: SchedaPersonale.profilo,
              onHome: _tornaHome,
              onProfilo: () {},
              onInArrivo: () => ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  const SnackBar(content: Text('Funzionalità in arrivo')),
                ),
            ),
          )
        else
          const SizedBox.shrink(),
      ],
    );
  }
}
