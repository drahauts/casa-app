import 'package:flutter/material.dart';

import '../ui/kit.dart';

class StatoVuotoAttivita extends StatelessWidget {
  const StatoVuotoAttivita({
    super.key,
    required this.completate,
    required this.nessunaCreata,
    required this.filtrato,
    required this.onAggiungi,
    required this.onReimposta,
  });
  final bool completate;
  final bool nessunaCreata;
  final bool filtrato;
  final VoidCallback onAggiungi;
  final VoidCallback onReimposta;
  @override
  Widget build(BuildContext context) {
    final titolo = filtrato
        ? 'Nessuna attività corrisponde ai filtri'
        : completate
        ? 'Nessuna attività completata'
        : 'Nessuna attività da fare';
    final frase = filtrato
        ? 'Prova a cambiare ricerca o filtri.'
        : completate
        ? 'Le attività che completi compariranno qui.'
        : nessunaCreata
        ? 'Aggiungi una nuova attività per organizzare le tue cose da fare.'
        : 'Hai completato tutte le attività. Puoi aggiungerne una nuova.';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Spazi.xl),
      child: Column(
        children: [
          ImmagineIcona(
            Immagini.calendario,
            dimensione: Misure.illustrazioneAutenticazione,
          ),
          const SizedBox(height: Spazi.xl),
          Text(
            titolo,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: Spazi.m),
          Text(
            frase,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: Spazi.xl),
          if (filtrato)
            TextButton(
              onPressed: onReimposta,
              child: const Text('Reimposta filtri'),
            )
          else
            FilledButton.icon(
              onPressed: onAggiungi,
              icon: const ImmagineIcona(Immagini.aggiungi),
              label: const Text('Nuova attività'),
            ),
        ],
      ),
    );
  }
}
