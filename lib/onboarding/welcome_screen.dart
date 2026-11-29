import 'package:flutter/material.dart';

import '../ui/kit.dart';
import 'widgets_autenticazione.dart';

/// La prima schermata per chi non ha ancora fatto l'accesso.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onAccedi});

  final VoidCallback onAccedi;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SfondoCasa(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Spazi.xl,
              vertical: Spazi.l,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: const IntestazioneAutenticazione(
                        titolo: 'Benvenuto a Casa',
                        sottotitolo: 'Spese, attività e tranquillità, in un unico posto.',
                        illustrazione: Immagini.casa,
                      ),
                    ),
                  ),
                ),
                PulsantePrimario(
                  key: const Key('welcome-primary-button'),
                  testo: 'Accedi',
                  onPressed: onAccedi,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
