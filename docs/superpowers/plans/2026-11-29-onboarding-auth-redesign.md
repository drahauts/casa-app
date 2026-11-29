# Piano: redesign onboarding e autenticazione

## Ambito

Applicare il brief allegato e le due schermate di riferimento al flusso esistente Flutter. La dashboard non cambia. L’icona 3D del lucchetto da integrare è `assets/lock.png` (1312×1199, PNG con alpha). Conservare il tema chiaro/scuro e centralizzare misure, colori e strutture condivise.

## Approccio

Separare benvenuto, accesso e registrazione come destinazioni distinte; riutilizzare un layout di autenticazione, campi, pulsante primario e controlli social condivisi. Estendere `OnboardingController` e `AuthRepository` senza spostare logica di sessione nelle schermate. Riutilizzare i tre asset esistenti: casa, lucchetto e wallet. Social login userà i flussi OAuth/ID-token supportati da Supabase Flutter, con callback gestiti dal client e configurazioni native/documentate, senza segreti nel client e senza esiti di autenticazione simulati. Il recupero password avrà il proprio flusso di link di recupero e impostazione della nuova password.

## File e responsabilità previste

- `lib/ui/tokens.dart`, `colori.dart`, `tema.dart`, `immagini.dart`, `kit.dart`: token, palette e asset condivisi.
- `lib/ui/base/` e un widget condiviso per l’autenticazione: pulsante gradiente, campi con prefissi, password mostra/nascondi, separatore e pulsanti provider accessibili.
- `lib/onboarding/` e `lib/app.dart`: benvenuto, accesso, registrazione, recupero password, navigazione e indicatore per i tre passaggi successivi all’autenticazione.
- `lib/auth/auth_repository.dart`, `lib/onboarding/onboarding_controller.dart`, `lib/main.dart`: provider email/social, recovery e aggiornamento della sessione.
- `pubspec.yaml`, `pubspec.lock`, configurazione Android/iOS: dipendenze strettamente necessarie, callback e capability Apple richieste. Nessuna credenziale segreta o placeholder presentato come funzionante.
- `test/onboarding/`, `test/auth/` (se necessario): copertura per UI, validazione, routing, annullamento, loading, errori, sessione e recovery.
- `ONBOARDING_IMPLEMENTATION.md`: report conclusivo, configurazioni esterne ancora necessarie, asset e verifica.

## Ordine di esecuzione

1. **Benvenuto e fondamenta visive:** aggiungere test di comportamento e layout; centralizzare le misure mancanti; usare l’illustrazione casa e il solo pulsante “Accedi”. Verificare light/dark e viewport stretto.
2. **Schermate accesso/registrazione:** testare prima la navigazione separata, i contenuti, la visibilità password, loading/errori e overflow; introdurre componenti condivisi e usare `lock.png` e `wallet.png`.
3. **Controller e autenticazione:** definire le nuove transizioni e gli eventi di sessione; estendere il repository per Google, Apple e recupero password; verificare errori, annullamento e route post-login con fake repository.
4. **Collegamento piattaforme:** aggiungere redirect/deep link e capability necessari, configurare i client ID tramite configurazione non segreta, mantenere i secret solo in Supabase; distinguere esplicitamente provider non configurati.
5. **Onboarding successivo al login:** indicatore da tre passaggi (nome, foto, casa), con test per utenti nuovi, profilo parziale e account già completato.
6. **Verifica finale:** `flutter analyze`, suite esistente, test nuovi, controllo responsive e temi; salvare `ONBOARDING_IMPLEMENTATION.md` con risultati e interventi manuali richiesti.

## Fuori ambito

Modifiche alla dashboard, funzionalità non legate all’onboarding/auth e ricreazione delle illustrazioni esistenti.

## Decisioni tecniche da verificare nel codice SDK

- Usare le versioni/API correnti compatibili con il vincolo Dart del progetto.
- Google richiede l’asset ufficiale multicolore e una superficie di pulsante consentita; Apple consente il pulsante solo logo se l’asset e le proporzioni ufficiali sono rispettati.
- Gli accessi social devono terminare in un evento auth reale del client Supabase. La chiusura del selettore o del browser non deve creare una sessione né mostrare successo.
- Redirect URI e credenziali reali dipendono dai progetti Apple, Google e Supabase dell’utente; il codice deve essere testabile senza tali credenziali e deve mostrare uno stato onesto quando non configurati.

## Revisione copertura

Copre tutte le sezioni del brief: token e temi; tre schermate visuali; asset casa/lucchetto/wallet; login e signup separati; social Google/Apple; reset password; sessione e navigazione; progress indicator aggiornato; accessibilità e responsive; configurazione iOS, Android e Supabase; analisi e test; report finale. La dashboard resta esclusa.
