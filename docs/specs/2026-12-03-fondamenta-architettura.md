# Fondamenta dell'architettura (Riverpod, sessione, go_router)

Data: 2026-12-03 · Branch: `refactor/fondamenta-architettura` · Regole: A5, A6, A7, A9, P3, P7

## Obiettivo

Mettere le basi di A5 (router unico), A6 (sessione e Casa attiva separate
dall'onboarding) e A7 (Riverpod con generazione del codice) senza riscrivere i
moduli. L'app si comporta come prima: stesse schermate, stessa splash, stesso
ingresso animato nel Wallet.

## Cosa cambia

### 1. Riverpod (A7)

- Pacchetti: `flutter_riverpod`, `riverpod_annotation`; in sviluppo
  `riverpod_generator`, `build_runner`. I file `*.g.dart` generati si
  salvano su git, così la CI non deve generarli.
- `ProviderScope` alla radice (`main.dart`).
- Provider `@Riverpod(keepAlive: true)` accanto a ogni repository:
  `authRepositoryProvider`, `profileRepositoryProvider`,
  `homeRepositoryProvider`, `speseRepositoryProvider`,
  `attivitaRepositoryProvider`, `allegatiRepositoryProvider(homeId)` (gli
  allegati appartengono a una Casa: chi lo usa passa l'id della Casa attiva).
- Provider di base: `supabaseClientProvider`, `preferenzeProvider`
  (SharedPreferences), `adessoProvider` (l'orologio), `sceglitoreFileProvider`.
- `onboardingControllerProvider` espone l'`OnboardingController` esistente
  (resta un `ChangeNotifier`: A7 dice di migrarlo quando si lavora sull'onboarding).
- I test usano `ProviderScope(overrides: …)` / un `ProviderContainer` con i
  finti di `test/fakes.dart`.

### 2. Sessione e Casa attiva (A6, P3, P7)

- Nuovo modulo `lib/sessione/` con `SessioneCorrente` (`Notifier`) e lo stato
  immutabile `Sessione`: numero della sessione, profilo dell'utente corrente,
  Casa attiva. Ospita anche la cache degli URL firmati della foto profilo
  (prima stava nell'onboarding).
- L'`OnboardingController` non conserva più profilo, casa e numero di
  sessione: li scrive nella `SessioneCorrente` mentre fa i suoi passi
  (accesso, profilo, scelta casa, uscita). Resta responsabile solo del passo
  da mostrare e delle operazioni di autenticazione.
- Il codice nuovo parla di "Casa attiva" (`casaAttiva`), non di "la casa della
  persona": niente assunzione "una persona = una Casa" (P3), anche se oggi il
  database ne restituisce una sola.
- P7: la pagina della Casa ha chiave `casa:<numero sessione>:<id Casa>` (come
  la `ValueKey` di prima): cambiando sessione o Casa si ricrea tutto, senza
  stato della Casa precedente. I dati precaricati all'avvio valgono solo per la
  stessa sessione e la stessa Casa, e si dimenticano al cambio di sessione.

### 3. go_router (A5)

Indirizzi:

| Indirizzo | Schermata |
|---|---|
| `/avvio` | Lettura dello stato (onboarding in `caricamento`), con errore e "Riprova" |
| `/onboarding` | I passi dell'onboarding (benvenuto, accesso, nome, foto, casa…) |
| `/home` | Home personale (orbita dei moduli) |
| `/wallet` | Wallet |
| `/profilo` | Profilo |

- Redirect: passo `caricamento` → `/avvio`; passi dell'onboarding →
  `/onboarding`; onboarding completato → da `/avvio`, `/onboarding` o `/` a
  `/home`. Il router si aggiorna quando cambiano onboarding o sessione.
- **Home, Wallet e Profilo sono la stessa pagina** (stessa chiave di pagina)
  con tre indirizzi. Motivo: il Wallet deve restare montato quando si torna
  alla Home (controller, filtri, scroll e testo scritto si conservano: lo
  verifica `ingresso_wallet_test`). Una transizione di pagina di go_router
  chiuderebbe la pagina del Wallet al ritorno e perderebbe lo stato. Così
  `SchermataCasa` continua a usare `TransizioneModulo` e la sua
  `LocalHistoryEntry` (Back interrompe l'ingresso, ritorno breve, movimento
  ridotto): l'animazione resta identica.
- `SchermataCasa` riceve la destinazione dall'indirizzo e, quando l'utente
  tocca un modulo o torna indietro, aggiorna l'indirizzo (`context.go`). Il
  cambio sullo schermo è immediato come prima; l'indirizzo segue.
- I moduli interni del Wallet (form di spesa e attività) restano con
  `Navigator.push`: A5 riguarda le destinazioni principali, il Wallet si
  sistema nel suo task.

### 4. Avvio

- La splash (`_CasaAvvio`, `SplashCasa`) resta fuori dal router: finché
  l'avvio non è pronto (dati caricati, animazione finita, avatar pronto) si
  mostra la splash al posto del router. Poi si mostra il router.
- `carica` riceve il `ProviderContainer`: inizializza Supabase, avvia
  l'onboarding e il precaricamento, e mette i `DatiCasaPrecaricati` nel loro
  provider. `CasaStartupData` contiene solo `supabaseConfigured`.

## Fuori da questo task

- Migrare `OnboardingController` e gli altri `ChangeNotifier` a `Notifier`.
- Spostare "Esci" e la logica di autenticazione in un servizio a parte.
- Dividere i moduli in `dati/` / `logica/` / `schermate/` (A1).
- Indirizzi per i singoli passi dell'onboarding e per i form del Wallet.

## Test

- Test esistenti verdi, cambiando solo il modo di montare l'app (provider e
  router al posto dei parametri del costruttore).
- `ingresso_wallet_test`: stesse aspettative, montato con le rotte reali di
  go_router.
- Nuovi test: `SessioneCorrente`, redirect del router, indirizzo che segue
  Home/Wallet/Profilo, Back dal Wallet.
- Golden invariati.
