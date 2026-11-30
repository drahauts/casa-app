import 'package:flutter/material.dart';

import 'home_personale_page.dart';

/// Un solo Navigator: il Wallet è un ingresso nella cronologia della route
/// principale. I suoi moduli continuano ad aprirsi con le route esistenti.
/// L'IndexedStack conserva controller, filtri e scroll quando si torna Home.
class SchermataCasa extends StatefulWidget {
  const SchermataCasa({
    super.key,
    this.nome,
    this.nomeCasa,
    required this.walletBuilder,
  });

  final String? nome;
  final String? nomeCasa;
  final Widget Function(VoidCallback onHome) walletBuilder;

  @override
  State<SchermataCasa> createState() => _SchermataCasaState();
}

class _SchermataCasaState extends State<SchermataCasa> {
  LocalHistoryEntry? _ingressoWallet;

  void _apriWallet() {
    if (_ingressoWallet != null) return;
    final ingresso = LocalHistoryEntry(
      onRemove: () {
        if (mounted && _ingressoWallet != null) {
          setState(() => _ingressoWallet = null);
        }
      },
    );
    ModalRoute.of(context)!.addLocalHistoryEntry(ingresso);
    setState(() {
      _ingressoWallet = ingresso;
    });
  }

  void _tornaHome() => _ingressoWallet?.remove();

  @override
  void dispose() {
    final ingresso = _ingressoWallet;
    _ingressoWallet = null;
    ingresso?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IndexedStack(
      index: _ingressoWallet == null ? 0 : 1,
      children: [
        HomePersonalePage(
          nome: widget.nome,
          nomeCasa: widget.nomeCasa,
          onWallet: _apriWallet,
          onHome: _tornaHome,
        ),
        widget.walletBuilder(_tornaHome),
      ],
    );
  }
}
