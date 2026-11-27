import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../onboarding/onboarding_controller.dart';

/// Home provvisoria: chi sei, in che casa sei e il codice per invitare.
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.controller, required this.fotoUrl});

  final OnboardingController controller;

  /// Crea l'URL firmato della foto (il bucket è privato).
  final Future<String?> Function(String fotoPath) fotoUrl;

  Future<void> _copia(BuildContext context, String codice) async {
    await Clipboard.setData(ClipboardData(text: codice));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Codice copiato')));
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final profilo = controller.profilo;
    final casa = controller.casa;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Casa'),
        actions: [
          TextButton(
            onPressed: controller.occupato ? null : controller.esci,
            child: const Text('Esci'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Center(
              child: _Avatar(fotoPath: profilo?.fotoPath, fotoUrl: fotoUrl),
            ),
            const SizedBox(height: 16),
            Text(
              'Ciao, ${profilo?.nome ?? ''}!',
              style: tema.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            if (casa != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Casa: ${casa.nome}',
                        style: tema.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: SelectableText(
                              'Codice invito: ${casa.codiceInvito}',
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _copia(context, casa.codiceInvito),
                            icon: const Icon(Icons.copy),
                            label: const Text('Copia'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Dai questo codice a chi vuole entrare nella casa.',
                        style: tema.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// La foto del profilo, oppure un'icona se non c'è.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.fotoPath, required this.fotoUrl});

  final String? fotoPath;
  final Future<String?> Function(String) fotoUrl;

  @override
  Widget build(BuildContext context) {
    const vuoto = CircleAvatar(radius: 48, child: Icon(Icons.person, size: 48));
    final path = fotoPath;
    if (path == null) return vuoto;
    return FutureBuilder<String?>(
      future: fotoUrl(path).catchError((_) => null),
      builder: (context, snapshot) {
        final url = snapshot.data;
        if (url == null) return vuoto;
        return CircleAvatar(
          radius: 48,
          foregroundImage: NetworkImage(url),
          onForegroundImageError: (_, _) {},
          child: const Icon(Icons.person, size: 48),
        );
      },
    );
  }
}
