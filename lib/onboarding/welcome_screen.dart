import 'package:flutter/material.dart';

import '../ui/kit.dart';

/// La prima schermata per chi non ha ancora fatto l'accesso.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onInizia});

  final VoidCallback onInizia;

  @override
  Widget build(BuildContext context) {
    final testi = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SfondoCasa(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(Spazi.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          // Il nome dell'app al posto del totale (spec §8.7).
                          TestoSfumato(
                            'Casa',
                            stile: testi.displaySmall!.copyWith(fontSize: 56),
                            sfumatura: CasaColori.of(context).sfumaturaTotale,
                          ),
                          const SizedBox(height: Spazi.l),
                          Text(
                            'Benvenuto a Casa',
                            style: testi.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: Spazi.s),
                          Text(
                            'Spese, cose da fare e storico della tua casa, '
                            'in un posto solo.',
                            style: testi.bodyMedium!.copyWith(
                              color: CasaColori.of(context).testoSecondario,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                FilledButton(onPressed: onInizia, child: const Text('Inizia')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
