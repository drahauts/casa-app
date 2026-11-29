import 'package:flutter/material.dart';

import '../ui/kit.dart';

/// Il messaggio d'errore del controller, in `erroreTesto`. Niente se è null.
class MessaggioErrore extends StatelessWidget {
  const MessaggioErrore(this.messaggio, {super.key});

  final String? messaggio;

  @override
  Widget build(BuildContext context) {
    final testo = messaggio;
    if (testo == null) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Text(
        testo,
        style: Theme.of(context).textTheme.bodyMedium!
            .copyWith(color: CasaColori.of(context).erroreTesto),
        textAlign: TextAlign.center,
      ),
    );
  }
}

/// Lo scheletro comune delle schermate dell'onboarding (spec del kit §8.7):
/// `SfondoCasa`, i puntini dei passi, un titolo grande, una frase e il corpo.
class SchermataOnboarding extends StatelessWidget {
  const SchermataOnboarding({
    super.key,
    this.passo,
    required this.titolo,
    this.frase,
    required this.corpo,
  });

  /// Il passo da 0 a 2 (nome, foto, casa).
  final int? passo;
  final String titolo;
  final String? frase;

  /// Occupa tutto lo spazio che resta: ogni schermata decide come scorre.
  final Widget corpo;

  static const totalePassi = 3;

  @override
  Widget build(BuildContext context) {
    final testi = Theme.of(context).textTheme;
    final passo = this.passo;
    final frase = this.frase;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SfondoCasa(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Spazi.l,
                  Spazi.l,
                  Spazi.l,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (passo != null) ...[
                      IndicatorePassi(totale: totalePassi, attivo: passo),
                      const SizedBox(height: Spazi.xl),
                    ],
                    // Come il titolo di una AppBar: per lo screen reader è
                    // un'intestazione, si raggiunge saltando tra i titoli.
                    Semantics(
                      header: true,
                      container: true,
                      child: Text(titolo, style: testi.headlineSmall),
                    ),
                    if (frase != null) ...[
                      const SizedBox(height: Spazi.s),
                      Text(frase, style: testi.bodySmall),
                    ],
                  ],
                ),
              ),
              Expanded(child: corpo),
            ],
          ),
        ),
      ),
    );
  }
}
