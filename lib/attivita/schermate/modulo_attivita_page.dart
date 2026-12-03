import 'package:flutter/material.dart';

import '../../ui/kit.dart';
import '../attivita.dart';
import '../attivita_controller.dart';
import '../attivita_page.dart';

/// Il modulo Attività aperto dalla Home (spec 2026-12-03-attivita-modulo):
/// la freccia per tornare alla Home, la lista delle attività con filtri e
/// carosello ([AttivitaPage]) e il + per aggiungerne una.
///
/// Non conosce il Wallet: aprire il modulo di un'attività lo decide chi la
/// mostra, con [onApri] e [onAggiungi].
class ModuloAttivitaPage extends StatefulWidget {
  const ModuloAttivitaPage({
    super.key,
    required this.controller,
    required this.onHome,
    required this.onApri,
    required this.onAggiungi,
    this.apertura = 0,
  });

  final AttivitaController controller;
  final VoidCallback onHome;
  final ValueChanged<Attivita> onApri;
  final VoidCallback onAggiungi;

  /// Cresce a ogni apertura del modulo. Dalla seconda si rileggono le
  /// attività: l'altra persona della Casa può averle cambiate.
  final int apertura;

  @override
  State<ModuloAttivitaPage> createState() => _ModuloAttivitaPageState();
}

class _ModuloAttivitaPageState extends State<ModuloAttivitaPage> {
  @override
  void didUpdateWidget(ModuloAttivitaPage vecchio) {
    super.didUpdateWidget(vecchio);
    if (widget.apertura > vecchio.apertura) widget.controller.carica();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      // La lista scorre sotto il +, che galleggia.
      extendBody: true,
      body: SfondoCasa(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spazi.l),
                child: Row(
                  children: [
                    // Il titolo "Attività" è già in cima alla lista.
                    PulsanteCerchio(
                      icona: Icons.arrow_back_rounded,
                      etichetta: 'Torna alla Home personale',
                      onPressed: widget.onHome,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AttivitaPage(
                  controller: widget.controller,
                  onApri: widget.onApri,
                  onAggiungi: widget.onAggiungi,
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: PiuGalleggiante(onPressed: widget.onAggiungi),
      ),
    );
  }
}
