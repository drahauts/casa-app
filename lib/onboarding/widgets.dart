import 'package:flutter/material.dart';

/// Il messaggio d'errore del controller, in rosso. Niente se è null.
class MessaggioErrore extends StatelessWidget {
  const MessaggioErrore(this.messaggio, {super.key});

  final String? messaggio;

  @override
  Widget build(BuildContext context) {
    final testo = messaggio;
    if (testo == null) return const SizedBox.shrink();
    return Text(
      testo,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
      textAlign: TextAlign.center,
    );
  }
}

/// Un piccolo indicatore di caricamento da mettere dentro un pulsante.
class IndicatoreNelPulsante extends StatelessWidget {
  const IndicatoreNelPulsante({super.key});

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(strokeWidth: 2),
    );
  }
}
