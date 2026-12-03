import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// Gli indirizzi delle destinazioni principali (A5).
abstract final class Rotte {
  /// Lettura dello stato all'avvio (onboarding in `caricamento`).
  static const avvio = '/avvio';

  /// I passi dell'onboarding (benvenuto, accesso, nome, foto, casa…).
  static const onboarding = '/onboarding';
}

/// Le destinazioni dentro la Casa. Hanno indirizzi diversi ma la stessa
/// pagina: Wallet e Attività restano montati quando si torna alla Home e
/// conservano il loro stato (controller, filtri, scroll).
enum DestinazioneCasa {
  home('/home'),
  wallet('/wallet'),
  attivita('/attivita'),
  profilo('/profilo');

  const DestinazioneCasa(this.percorso);

  final String percorso;
}

/// Costruisce il contenuto della Casa per [destinazione]. [vai] cambia
/// l'indirizzo, per esempio quando l'utente apre il Wallet.
typedef CostruttoreCasa = Widget Function(
  BuildContext context,
  DestinazioneCasa destinazione,
  ValueChanged<DestinazioneCasa> vai,
);

/// Una rotta per ogni [DestinazioneCasa], tutte con la pagina di chiave
/// [chiave]: il Navigator aggiorna la stessa pagina invece di crearne una
/// nuova, quindi niente transizione di pagina e niente stato perso.
/// L'ingresso animato lo fa `SchermataCasa` con `TransizioneModulo`.
List<GoRoute> rotteCasa({
  required LocalKey Function() chiave,
  required CostruttoreCasa costruisci,
}) => [
  for (final destinazione in DestinazioneCasa.values)
    GoRoute(
      path: destinazione.percorso,
      pageBuilder: (context, state) {
        final router = GoRouter.of(context);
        return NoTransitionPage<void>(
          key: chiave(),
          child: costruisci(
            context,
            destinazione,
            (nuova) => router.go(nuova.percorso),
          ),
        );
      },
    ),
];
