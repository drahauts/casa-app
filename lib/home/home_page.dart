import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../onboarding/onboarding_controller.dart';
import '../ui/kit.dart';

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
    final testi = Theme.of(context).textTheme;
    final profilo = controller.profilo;
    final casa = controller.casa;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SfondoCasa(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(Spazi.l),
            children: [
              Row(
                children: [
                  _Avatar(
                    nome: profilo?.nome ?? '',
                    fotoPath: profilo?.fotoPath,
                    fotoUrl: fotoUrl,
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: controller.occupato ? null : controller.esci,
                    child: const Text('Esci'),
                  ),
                ],
              ),
              const SizedBox(height: Spazi.l),
              Text('Ciao, ${profilo?.nome ?? ''}!', style: testi.headlineSmall),
              const SizedBox(height: Spazi.xl),
              if (casa != null) ...[
                SuperficieVetro(
                  child: Row(
                    children: [
                      Icon(
                        Icons.home_rounded,
                        color: CasaColori.of(context).primario,
                      ),
                      const SizedBox(width: Spazi.m),
                      Expanded(
                        child: Text(
                          'Casa: ${casa.nome}',
                          style: testi.titleMedium,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Spazi.m),
                CardCodiceInvito(
                  codice: casa.codiceInvito,
                  onCopia: () => _copia(context, casa.codiceInvito),
                ),
                const SizedBox(height: Spazi.s),
                Text(
                  'Dai questo codice a chi vuole entrare nella casa.',
                  style: testi.bodySmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// La foto del profilo (dall'URL firmato), oppure l'iniziale del nome.
class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.nome,
    required this.fotoPath,
    required this.fotoUrl,
  });

  final String nome;
  final String? fotoPath;
  final Future<String?> Function(String) fotoUrl;

  @override
  Widget build(BuildContext context) {
    final senzaFoto = AvatarCasa(nome: nome, dimensione: Misure.avatarGrande);
    final path = fotoPath;
    if (path == null) return senzaFoto;
    return FutureBuilder<String?>(
      future: fotoUrl(path).catchError((_) => null),
      builder: (context, snapshot) {
        final url = snapshot.data;
        if (url == null) return senzaFoto;
        return AvatarCasa(
          nome: nome,
          foto: NetworkImage(url),
          dimensione: Misure.avatarGrande,
        );
      },
    );
  }
}
