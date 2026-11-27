import 'package:flutter/material.dart';

/// La prima schermata per chi non ha ancora fatto l'accesso.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onInizia});

  final VoidCallback onInizia;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.home_rounded,
                  size: 72,
                  color: tema.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Benvenuto in Casa',
                  style: tema.textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Spese, cose da fare e storico della tua casa, in un posto solo.',
                  style: tema.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                FilledButton(onPressed: onInizia, child: const Text('Inizia')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
