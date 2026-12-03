import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../attivita/schermate/modulo_attivita_page.dart';
import 'moduli_casa.dart';

/// Il modulo Attività della Casa [homeId], collegato ai provider: le attività
/// sono le stesse della Dashboard del Wallet e il modulo di un'attività può
/// aprire una spesa collegata (per questo serve anche [speseCasaProvider]).
class SchermataAttivita extends ConsumerWidget {
  const SchermataAttivita({
    super.key,
    required this.homeId,
    required this.onHome,
    this.apertura = 0,
  });

  final String homeId;
  final VoidCallback onHome;

  /// Vedi [ModuloAttivitaPage.apertura].
  final int apertura;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Restano in vita finché il modulo è montato.
    ref.watch(speseCasaProvider(homeId));
    final attivita = ref.watch(attivitaCasaProvider(homeId));
    return ModuloAttivitaPage(
      controller: attivita,
      apertura: apertura,
      onHome: onHome,
      onApri: (a) => apriAttivita(context, ref, homeId, a),
      onAggiungi: () => apriAttivita(context, ref, homeId),
    );
  }
}
