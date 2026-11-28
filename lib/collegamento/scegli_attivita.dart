import 'package:flutter/material.dart';

import '../attivita/attivita.dart';
import '../ui/kit.dart';

/// Il foglio "Collega a un'attività" del modulo della spesa (spec §7.3).
///
/// Restituisce `(attivita: null)` per "Nessuna", l'attività toccata, oppure
/// null se il foglio si chiude senza scegliere.
Future<({Attivita? attivita})?> scegliAttivita(
  BuildContext context, {
  required List<Attivita> attivita,
}) {
  return showModalBottomSheet<({Attivita? attivita})>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _Foglio(attivita: attivita),
  );
}

class _Foglio extends StatelessWidget {
  const _Foglio({required this.attivita});

  final List<Attivita> attivita;

  @override
  Widget build(BuildContext context) {
    final testi = Theme.of(context).textTheme;
    final aperte = attivita.where((a) => !a.fatta);
    final fatte = attivita.where((a) => a.fatta);
    Widget voce(Attivita a) => ListTile(
      minTileHeight: Misure.areaMinima,
      leading: Icon(
        a.fatta ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
      ),
      title: Text(a.titolo),
      subtitle: a.fatta ? const Text('Fatta') : null,
      onTap: () => Navigator.of(context).pop((attivita: a)),
    );
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.8,
        ),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(Spazi.l, 0, Spazi.l, Spazi.l),
          children: [
            Text("Collega a un'attività", style: testi.titleLarge),
            const SizedBox(height: Spazi.s),
            ListTile(
              minTileHeight: Misure.areaMinima,
              leading: const Icon(Icons.link_off_rounded),
              title: const Text('Nessuna'),
              onTap: () =>
                  Navigator.of(context).pop((attivita: null as Attivita?)),
            ),
            ...aperte.map(voce),
            ...fatte.map(voce),
          ],
        ),
      ),
    );
  }
}
