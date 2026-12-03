import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../impostazioni/impostazioni_page.dart';
import '../onboarding/onboarding_controller.dart';
import '../onboarding/onboarding_page.dart';
import '../principale/schermata_attivita.dart';
import '../principale/schermata_casa.dart';

import '../principale/schermata_principale.dart';
import '../sessione/sessione.dart';
import 'rotte.dart';

part 'router.g.dart';

/// Dove deve stare l'app, dato il passo dell'onboarding e l'indirizzo
/// attuale [posizione]. Null: l'indirizzo va bene così.
String? redirectCasa(OnboardingStep passo, String posizione) {
  final obbligata = switch (passo) {
    OnboardingStep.caricamento => Rotte.avvio,
    OnboardingStep.completato => null,
    _ => Rotte.onboarding,
  };
  if (obbligata != null) return posizione == obbligata ? null : obbligata;
  // Onboarding completato: fuori dalla Casa si torna alla Home.
  final inCasa = DestinazioneCasa.values.any((d) => d.percorso == posizione);
  return inCasa ? null : DestinazioneCasa.home.percorso;
}

/// Il router unico dell'app (A5). Si legge solo dopo l'avvio: l'onboarding
/// usa i repository di Supabase.
@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final onboarding = ref.watch(onboardingControllerProvider);
  // Anche la sessione (Casa attiva, profilo) può cambiare la pagina.
  final sessioneCambiata = ValueNotifier(0);
  ref.listen(sessioneCorrenteProvider, (_, _) => sessioneCambiata.value++);

  final router = GoRouter(
    initialLocation: Rotte.avvio,
    refreshListenable: Listenable.merge([onboarding, sessioneCambiata]),
    redirect: (context, state) => redirectCasa(onboarding.step, state.uri.path),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => Rotte.avvio),
      GoRoute(
        path: Rotte.avvio,
        pageBuilder: (context, state) => NoTransitionPage<void>(
          child: CaricamentoPage(controller: onboarding),
        ),
      ),
      GoRoute(
        path: Rotte.onboarding,
        pageBuilder: (context, state) => NoTransitionPage<void>(
          child: OnboardingPage(controller: onboarding),
        ),
      ),
      ...rotteCasa(
        // P7: cambiando sessione o Casa la pagina si ricrea da zero.
        chiave: () {
          final sessione = ref.read(sessioneCorrenteProvider);
          return ValueKey('casa:${sessione.numero}:${sessione.casaAttiva?.id}');
        },
        costruisci: (context, destinazione, vai) =>
            PaginaCasa(destinazione: destinazione, onDestinazione: vai),
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    sessioneCambiata.dispose();
  });
  return router;
}

/// Home, Wallet, Attività e Profilo della Casa attiva.
class PaginaCasa extends ConsumerWidget {
  const PaginaCasa({
    super.key,
    required this.destinazione,
    required this.onDestinazione,
  });

  final DestinazioneCasa destinazione;
  final ValueChanged<DestinazioneCasa> onDestinazione;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessione = ref.watch(sessioneCorrenteProvider);
    final casa = sessione.casaAttiva;
    return SchermataCasa(
      // La chiave cambia con la sessione e la Casa: dopo "Esci" e un altro
      // accesso si crea un nuovo Wallet, senza i dati della Casa di prima.
      key: ValueKey('${sessione.numero}:${casa?.id}'),
      nome: sessione.profilo?.nome,
      nomeCasa: casa?.nome,
      destinazione: destinazione,
      onDestinazione: onDestinazione,
      profiloBuilder: () => const ImpostazioniPage.integrata(),
      walletBuilder: (onHome) => casa == null
          // Solo per un attimo, mentre la sessione cambia.
          ? const SizedBox.shrink()
          : SchermataPrincipale(
              homeId: casa.id,
              onHome: onHome,
              // "Vedi tutte" passa dal router, come ogni destinazione.
              onAttivita: () => onDestinazione(DestinazioneCasa.attivita),
            ),
      attivitaBuilder: (onHome, apertura) => casa == null
          ? const SizedBox.shrink()
          : SchermataAttivita(
              homeId: casa.id,
              onHome: onHome,
              apertura: apertura,
            ),
    );
  }
}
