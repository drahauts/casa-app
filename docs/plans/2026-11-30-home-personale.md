# Home personale 3D

Specifica: task e screenshot forniti dall’utente il 30 novembre 2026.
Esecuzione iniziale autorizzata senza commit né push. Con la richiesta successiva del 30 novembre 2026 l’utente ha autorizzato commit, push del branch e build IPA tramite il workflow iOS esistente.

## Scelte

- Base Git: `develop`, branch di lavoro `feature/new-home`; conservare i file locali preesistenti.
- Conservare il kit UI (`CasaColori`, `SuperficieVetro`, `Saluto`, `ImmagineIcona`, font e spazi).
- Home personale come ingresso autenticato. `SchermataPrincipale` resta il Wallet e conserva dashboard, controller e navigazione interna.
- Un solo Navigator. Una `LocalHistoryEntry` apre il Wallet: indietro di sistema torna alla Home; i form continuano a usare le route esistenti. Un `IndexedStack` conserva lo stato dei due livelli senza mostrare entrambe le barre.
- Quattro card condividono `CardFunzione`. Nessun modulo futuro, dato simulato, servizio o dipendenza aggiunta.
- Usare `settings.png` (nome effettivo) e registrare i tre PNG nel manifest. Manca il diario 3D: icona nativa come fallback del kit.
- Non esiste una pagina Profilo autonoma: la voce mostra lo stesso snackbar delle funzioni future. Il profilo e le impostazioni esistenti restano nel Wallet.

## Lavoro e verifiche

- [x] Lettura regole, stato Git, branch, architettura, asset e temi.
- [x] Baseline: 640 test superati.
- [x] Test dei nuovi comportamenti prima dell’implementazione (RED: Home personale e ingressi mancanti).
- [x] Home, card riutilizzabile, barra principale e integrazione Wallet.
- [x] Test di navigazione, stato conservato, toast, asset, temi e schermi piccoli.
- [x] Analisi statica, suite completa e revisione finale.

Nessun `AGENTS.md` o `CLAUDE.md` fisico trovato nel repository; applicate le istruzioni AGENTS fornite in conversazione e le specifiche in `docs/specs/`, con precedenza alla task corrente.

## File creati

- `lib/principale/home_personale_page.dart`: header, Casa attiva, Case, griglia e diario; unico callback per gli snackbar delle funzioni future.
- `lib/principale/schermata_casa.dart`: navigazione personale/Wallet e conservazione dello stato.
- `lib/ui/dashboard/card_funzione.dart`: card illustrata condivisa e accessibile.
- `lib/ui/navigazione/barra_personale.dart`: cinque voci, Home centrale rialzata, sfocatura e semantica.
- `test/principale/home_personale_test.dart`: 12 test di comportamento e adattamento.
- `test/principale/home_personale_golden_test.dart`: due test visivi.
- `test/principale/goldens/home_personale_dark.png` e `home_personale_light.png`: anteprime di riferimento, controllate visivamente.
- Questo documento: decisioni, elenco file e resoconto delle verifiche.

## File modificati

- `lib/app.dart`: ingresso autenticato sulla Home personale.
- `lib/principale/schermata_principale.dart`: pulsante di ritorno alla Home; dashboard, form e controller esistenti conservati.
- `lib/ui/colori.dart`: gradiente del vetro derivato dai token esistenti, senza modificare le palette.
- `lib/ui/dashboard/saluto.dart`: azione personalizzabile per riutilizzare il saluto con il pulsante notifiche.
- `lib/ui/immagini.dart`: percorsi centralizzati e sagome delle illustrazioni, senza modificare i PNG.
- `lib/ui/kit.dart`: esportazione dei due nuovi componenti condivisi.
- `pubspec.yaml`: registrazione dei tre asset aggiunti dall’utente; nessuna nuova dipendenza.
- `test/app_test.dart`, `test/avvio/precaricamento_casa_test.dart`, `test/onboarding/aspetto_test.dart`: percorso aggiornato a Home → Wallet → funzionalità esistente.

## Asset

| File | Dimensioni | Uso |
| --- | --- | --- |
| `assets/icon/casa_house.png` | 1312×1199 | Sezione Case |
| `assets/icon/wallet.png` | 1312×1199 | Wallet |
| `assets/icon/archive.png` | 1254×1254 | Archivio |
| `assets/icon/person.png` | 1470×1070 | Persone |
| `assets/icon/settings.png` | 1254×1254 | Impostazioni |

Tutti i file sono PNG con canale alpha, caricati con proporzioni conservate e inclusi nel bundle web verificato. I tre nuovi PNG erano già presenti come file locali non tracciati; non sono stati rinominati né modificati. Il nome reale è `settings.png`, non `setting.png`.

L’asset 3D del diario manca: il fallback usa l’icona nativa `auto_stories_rounded`, in attesa dell’illustrazione. Non è stata generata alcuna immagine né introdotta una pagina diario.

## Verifiche eseguite

- `flutter analyze`: nessun problema rilevato.
- `dart format --output=none --set-exit-if-changed` sui 15 file Dart interessati: nessuna modifica necessaria.
- Test Home: ingresso autenticato, dati reali del contesto e stato neutro senza Casa; ordine e selezione delle voci; tutti i messaggi futuri; Wallet, form spesa e Back di sistema; filtri, ricerca e scroll dopo ritorno alla Home; ridimensionamento e cambio tema; logout/accesso alla stessa casa senza cronologia residua.
- Layout: temi chiaro/scuro, larghezze 320/390/480 px, testo 1,5×, safe area e aree di tocco di almeno 48×48 px. Nessun overflow rilevato.
- Golden: due anteprime 390×844; card compatte e diario visibile, Home centrale rialzata. Le illustrazioni usano gli asset effettivi del repository.
- `flutter build web --release --no-pub`: riuscito, output in `build/web`; controllata la presenza di tutti e cinque i PNG nel bundle. Nessuna pubblicazione. Build di sola verifica senza configurazione Supabase.
- Revisione indipendente del codice e seconda verifica della barra aggiornata: nessun difetto concreto rilevato; aggiunti i controlli suggeriti su conservazione dello stato, Back e sessione.

`flutter test --reporter expanded`: **654 test superati, 0 falliti**, inclusi i 640 test esistenti e i 14 aggiunti (12 di comportamento e 2 golden). I test di spese, attività, storico, allegati, dashboard e onboarding passano. Restano alcuni avvisi di hit-test nei test esistenti del carosello attività a testo ingrandito: i relativi file e componenti non sono stati modificati.

Le verifiche usano i repository finti già predisposti dal progetto; non sono stati modificati dati reali né eseguiti test manuali su telefoni Android/iOS. Nessun errore introdotto rimasto aperto. L’unico asset richiesto ancora da fornire è l’illustrazione 3D del diario.

## Git

Branch creato da `develop`: `feature/new-home`, base `cba136f`.
Al termine dell’implementazione iniziale, modifiche lasciate nel working tree senza commit, push o merge. La successiva richiesta autorizza la pubblicazione del branch e la build iOS, senza merge su `develop` o `main`.
Il file locale preesistente `.claude/settings.local.json` è stato conservato.

Per la pubblicazione, `.claude/settings.local.json` è stato escluso tramite `.gitignore`: resta sul computer. Il commit comprende codice, test, golden, documentazione e i tre PNG forniti dall’utente. La build iOS usa `.github/workflows/ios.yml` sul branch `feature/new-home` e produce l’IPA non firmato configurato dal progetto.

Stato al termine della task iniziale: 10 file tracciati modificati; 9 file creati per la task (4 Dart applicativi, 2 Dart di test, 2 PNG golden e questo documento); i 4 file locali non tracciati già presenti conservati (configurazione Claude e i tre PNG dell’utente). Nessun file eliminato. `git diff --check` non segnalava problemi; `HEAD` era `cba136f`.
