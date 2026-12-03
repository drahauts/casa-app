# Piano: fondamenta dell'architettura

Specifica: [docs/specs/2026-12-03-fondamenta-architettura.md](../specs/2026-12-03-fondamenta-architettura.md)

1. **Pacchetti.** `flutter_riverpod`, `riverpod_annotation`, `go_router`;
   dev: `riverpod_generator`, `build_runner`.
2. **Provider di base.** `lib/core/supabase_client.dart`,
   `lib/core/preferenze.dart`, `lib/core/orologio.dart`; provider accanto ai
   repository (auth, profilo, casa, spese, attività, allegati per Casa) e al
   sceglitore di file. `dart run build_runner build`.
3. **Sessione.** `lib/sessione/sessione.dart`: stato `Sessione` e notifier
   `SessioneCorrente` (nuova sessione, profilo, Casa attiva, chiusura, URL
   della foto con cache). Test unitari.
4. **Onboarding.** `OnboardingController` riceve la `SessioneCorrente` e ci
   scrive profilo, Casa e numero di sessione; tolti i suoi campi e la cache
   della foto. `onboardingControllerProvider`. Test aggiornati (leggono la
   sessione).
5. **Precaricamento.** `precaricatiProvider` (si azzera al cambio di
   sessione); `PrecaricamentoCasa` legge la Casa attiva dalla sessione.
6. **Router.** `lib/router/rotte.dart` (indirizzi, `DestinazioneCasa`,
   `rotteCasa`) e `lib/router/router.dart` (`routerProvider` con redirect).
   `SchermataCasa` riceve la destinazione e aggiorna l'indirizzo.
7. **Pagine.** `SchermataPrincipale` e `ImpostazioniPage` leggono repository,
   sessione e onboarding dai provider.
8. **App e main.** `CasaApp` con `MaterialApp.router`; splash fuori dal
   router; `main.dart` con `ProviderScope` e `carica(container)`.
9. **Test.** Helper `contenitoreDiProva` in `test/fakes.dart`; adattare il
   montaggio dei test; nuovi test di sessione e router.
10. **Verifiche G5.** `build_runner`, `flutter analyze`, `flutter test`
    completo in background, controllo visivo chiaro/scuro se possibile.
11. **Commit, push, PR verso `develop`.**
