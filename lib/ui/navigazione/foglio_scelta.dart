import 'package:flutter/material.dart';

import '../base/superficie_vetro.dart';
import '../colori.dart';
import '../tokens.dart';

enum SceltaAggiunta { spesa, attivita }

/// Il foglio dal basso che si apre con il +: "Cosa vuoi aggiungere?"
/// (spec §8.4). Restituisce la scelta, oppure null se si chiude.
Future<SceltaAggiunta?> mostraFoglioScelta(BuildContext context) {
  return showModalBottomSheet<SceltaAggiunta>(
    context: context,
    builder: (context) => const _FoglioScelta(),
  );
}

class _FoglioScelta extends StatelessWidget {
  const _FoglioScelta();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Spazi.l, 0, Spazi.l, Spazi.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Cosa vuoi aggiungere?',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: Spazi.l),
            const IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _Opzione(
                      scelta: SceltaAggiunta.spesa,
                      icona: Icons.euro_rounded,
                      testo: 'Spesa',
                    ),
                  ),
                  SizedBox(width: Spazi.m),
                  Expanded(
                    child: _Opzione(
                      scelta: SceltaAggiunta.attivita,
                      icona: Icons.task_alt_rounded,
                      testo: 'Attività',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Opzione extends StatelessWidget {
  const _Opzione({
    required this.scelta,
    required this.icona,
    required this.testo,
  });

  final SceltaAggiunta scelta;
  final IconData icona;
  final String testo;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    return Semantics(
      button: true,
      child: SuperficieVetro(
        raggio: Raggi.grande,
        padding: const EdgeInsets.all(Spazi.l),
        onTap: () => Navigator.of(context).pop(scelta),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icona, size: 32, color: c.primario),
            const SizedBox(height: Spazi.s),
            Text(testo, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    );
  }
}
