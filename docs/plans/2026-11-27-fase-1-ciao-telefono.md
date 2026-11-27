# Fase 1 – "Ciao telefono": piano di lavoro

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Obiettivo:** l'app minima della Fase 0 gira su un **iPhone vero** (`.ipa` creato da GitHub Actions e installato con Sideloadly) e su **Android** (APK compilato sul PC), ed è pubblicata come release `v0.1.0` scaricabile anche dal padre.

**Architettura:** l'APK si compila **sul PC Windows**, sempre con la stessa chiave. L'`.ipa` si compila su un runner **macOS** di GitHub Actions, **senza firma**: la firma la mette Sideloadly con l'Apple ID dello sviluppatore. URL e chiave Supabase arrivano in CI dalle **variabili della repo** (non segreti, perché sono pubbliche per natura). Una release GitHub `v0.1.0` raccoglie APK e `.ipa`.

**Tecnologie:** Flutter 3.47.5 · GitHub Actions (`macos-15`) · `gh` · Android SDK 36 con l'emulatore `Pixel_9` · Sideloadly.

**Spec:** [docs/specs/2026-11-27-assistente-casa-design.md](../specs/2026-11-27-assistente-casa-design.md), sezioni 5, 6.1 (Strada A), 7.1 e 7.6 (fase 1).

**Modo di lavorare (dal CLAUDE.md dello sviluppatore):** un passo alla volta, con una spiegazione dopo ogni pezzo e la conferma dello sviluppatore prima di andare avanti. I passi con 👤 li fa **lo sviluppatore**: Apple ID, installazioni sul suo PC e azioni sull'iPhone.

## Vincoli globali

- Flutter **3.47.5** stable, sia in locale sia in **tutti** i workflow.
- Nome visibile dell'app: **"Casa"** (con la C maiuscola) su iOS, Android e web.
- Versione: **`0.1.0+1`** in `pubspec.yaml`, e tag **`v0.1.0`**.
- ID dell'app invariato: `io.github.drahauts.casa`.
- **Nessun segreto nella repo né nei workflow.** In CI vanno solo `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY`, come **variabili** della repo. Mai la password del database né chiavi `sb_secret_…` / `service_role`.
- I commit usano l'email noreply (già impostata con `git config --local`). Prima di ogni push si verifica `git log -1 --format=%ae`.
- Le chiavi e i comandi restano quelli della Fase 0: `--dart-define-from-file`, con `env/*.json` ignorati da git.

## Possibili problemi da controllare

1. **Build iOS senza variabili** (mancanti o vuote): l'`.ipa` mostrerebbe "Supabase non configurato" senza che nessuno se ne accorga. Il workflow deve **fallire** se le variabili sono vuote (Task 3).
2. **Android release senza permesso INTERNET:** il template lo mette solo nelle build debug e profile, quindi dalla Fase 2 l'app installata non raggiungerebbe Supabase. Va aggiunto al manifest `main` (Task 2).
3. **`.ipa` con la struttura sbagliata:** Sideloadly lo rifiuta se `Runner.app` non è dentro `Payload/`. Va verificato con l'elenco dello zip (Task 3).
4. **APK firmato con la chiave di debug di questo PC:** gli aggiornamenti sul telefono del padre funzionano solo se compilati **da questo PC**. Va scritto nel README (Task 2). Una chiave di rilascio vera arriverà quando servirà il Play Store.
5. **La CI dell'iOS che parte a ogni push:** consumerebbe minuti macOS e rallenterebbe. Il workflow iOS parte **solo** a mano (`workflow_dispatch`) o con un tag `v*` (Task 3).

---

### Task 1: Nome "Casa" e versione 0.1.0

**File:**
- Modifica: `pubspec.yaml` (`description`, `version`)
- Modifica: `android/app/src/main/AndroidManifest.xml` (`android:label`)
- Modifica: `web/index.html` (`<title>`, `apple-mobile-web-app-title`, `description`)
- Modifica: `web/manifest.json` (`name`, `short_name`, `description`)

**Interfacce:** produce la versione `0.1.0+1`, usata dai Task 2, 3 e 5.

Sono file di configurazione: non c'è un test Dart. La verifica è il passo 2.

- [ ] **Passo 1: aggiornare i file**
  - Nome visibile: `Casa`
  - Descrizione: `Assistente di casa: spese, cose da fare e storico.`
  - In `pubspec.yaml`: `version: 0.1.0+1`
- [ ] **Passo 2: verificare**

  Esegui: `git grep -n -i "A new Flutter project"` → nessun risultato.
  Esegui: `git grep -n 'label="casa"\|<title>casa'` → nessun risultato.
  Esegui: `flutter analyze` e `flutter test` → "No issues found!" e tutti i test passano.
- [ ] **Passo 3: commit**

  `git commit -m "chore: nome Casa e versione 0.1.0"`

---

### Task 2: Primo APK Android

**File:**
- Modifica: `android/app/src/main/AndroidManifest.xml` (aggiungere `<uses-permission android:name="android.permission.INTERNET"/>`)
- Modifica: `README.md` (sezione "Android", con la nota sulla chiave di questo PC)

**Interfacce:**
- Consuma: la versione `0.1.0+1` dal Task 1.
- Produce: il file `build/app/outputs/flutter-apk/app-release.apk`, che il Task 5 allega alla release come `casa-0.1.0.apk`.

- [ ] **Passo 1: permesso INTERNET** nel manifest `main`.

  Verifica: `git grep -n "android.permission.INTERNET" android/app/src/main/AndroidManifest.xml` → 1 risultato.
- [ ] **Passo 2: compilare l'APK**

  Esegui: `flutter build apk --release --dart-define-from-file=env/dev.json`
  Risultato atteso: `✓ Built build\app\outputs\flutter-apk\app-release.apk`.
- [ ] **Passo 3: provarlo sull'emulatore**

  Esegui: `flutter emulators --launch Pixel_9` e aspetta la schermata Home. Poi: `flutter install --release -d emulator-5554`.
  Apri l'app "Casa" dall'elenco app.
  Risultato atteso: icona e nome **"Casa"**, barra "Casa" e testo **"Supabase configurato ✅"** (verificato con uno screenshot dell'emulatore).
- [ ] **Passo 4: README.** Nella sezione "Android":
  - come compilare l'APK;
  - l'avviso che gli aggiornamenti vanno compilati **da questo PC**, perché la chiave è quella di debug.
- [ ] **Passo 5: commit**

  `git commit -m "feat(android): permesso internet e istruzioni per l'APK"`

---

### Task 3: `.ipa` iOS da GitHub Actions

**File:**
- Crea: `.github/workflows/ios.yml`
- Configura (fuori dalla repo): le variabili della repo `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY`

**Interfacce:**
- Produce: un artifact `casa-ipa` che contiene `casa-<versione>.ipa`. Su un tag `v*`, lo stesso file viene caricato nella release del tag (usato dal Task 5).

- [ ] **Passo 1: variabili della repo**

  Esegui `gh variable set SUPABASE_URL` e `gh variable set SUPABASE_PUBLISHABLE_KEY`, prendendo i valori da `env/dev.json` **senza stamparli nel log**.
  Verifica: `gh variable list` mostra i due nomi.
- [ ] **Passo 2: scrivere `ios.yml`**
  - **Trigger:** `workflow_dispatch` e `push` con `tags: ['v*']`.
  - **Permessi:** `contents: write`, solo per caricare il file nella release.
  - **Job** su `macos-15`:
    1. `actions/checkout@v5`
    2. `subosito/flutter-action@v2` con `3.47.5` stable
    3. `flutter pub get`
    4. **guardia:** se `vars.SUPABASE_URL` o `vars.SUPABASE_PUBLISHABLE_KEY` sono vuote → `exit 1` con il messaggio "Variabili Supabase mancanti"
    5. scrivere `env/ci.json` con le due variabili
    6. `flutter build ios --release --no-codesign --dart-define-from-file=env/ci.json`
    7. impacchettare: `mkdir Payload && cp -R build/ios/iphoneos/Runner.app Payload/ && zip -qry casa-<versione>.ipa Payload`, dove la versione si legge da `pubspec.yaml`
    8. `actions/upload-artifact@v4` con nome `casa-ipa`
    9. solo se `github.ref_type == 'tag'`: `gh release upload ${{ github.ref_name }} casa-*.ipa --clobber`
- [ ] **Passo 3: commit e push**

  `git commit -m "ci(ios): ipa non firmato da GitHub Actions"` e poi `git push`.
- [ ] **Passo 4: lancio manuale e verifica**

  Esegui: `gh workflow run ios.yml` e poi `gh run watch` → ✓ verde.
  Esegui: `gh run download <id> -n casa-ipa -D <cartella temporanea>`, e sullo zip `unzip -l` → contiene `Payload/Runner.app/Runner` e `Payload/Runner.app/Info.plist`.
  Esegui: leggere `CFBundleIdentifier` da quell'`Info.plist` → `io.github.drahauts.casa`.

---

### Task 4 👤: Sideloading sull'iPhone dello sviluppatore

**File:** nessuno. Tutto avviene sul PC e sull'iPhone dello sviluppatore, con Claude che guida passo per passo.

**Interfacce:** consuma il file `casa-0.1.0.ipa` del Task 3.

- [ ] **Passo 1 👤:** installa l'app **"Dispositivi Apple"** (Apple Devices) dal Microsoft Store. Serve per i driver dell'iPhone su Windows.
- [ ] **Passo 2 👤:** scarica e installa **Sideloadly** dal sito ufficiale `sideloadly.io`.
- [ ] **Passo 3 👤:** collega l'iPhone con il cavo e tocca "Autorizza questo computer".
- [ ] **Passo 4 👤:** in Sideloadly trascina il file `.ipa`, inserisci **il tuo Apple ID** (lo scrivi solo tu) e premi **Start**.
- [ ] **Passo 5 👤:** sull'iPhone:
  - **Impostazioni → Privacy e sicurezza → Modalità sviluppatore → Attiva** (l'iPhone si riavvia);
  - poi **Impostazioni → Generali → VPN e gestione dispositivi** → autorizza il tuo Apple ID.
- [ ] **Passo 6 👤: verifica.** Apri "Casa" sull'iPhone.

  Risultato atteso: barra "Casa" e testo **"Supabase configurato ✅"**.
  Promemoria: con un Apple ID gratuito l'app **scade dopo 7 giorni**. Per rinnovarla si ripete il passo 4.

---

### Task 5: Release `v0.1.0`

**File:** nessuno nel codice.

**Interfacce:** consuma l'APK del Task 2 e il workflow iOS del Task 3.

- [ ] **Passo 1: creare la release con l'APK**

  Copia l'APK in `casa-0.1.0.apk`, poi esegui:
  `gh release create v0.1.0 casa-0.1.0.apk --title "Casa 0.1.0" --notes "<note in italiano: cosa contiene e come installarla su Android e iPhone>"`

  Creare la release crea anche il tag `v0.1.0`, che fa partire `ios.yml`.
- [ ] **Passo 2: verifica**

  Esegui: `gh run watch` sul run iOS del tag → ✓ verde.
  Esegui: `gh release view v0.1.0` → gli allegati sono `casa-0.1.0.apk` e `casa-0.1.0.ipa`.
- [ ] **Passo 3 👤 (facoltativo):** manda al padre il link della release, così scarica `casa-0.1.0.apk` sul suo Android e consente l'installazione da "origini sconosciute". Per ora l'app mostra solo lo stato di Supabase: è una prova.

---

**Fine della Fase 1:** l'app "Casa" gira su iPhone e su Android, e ogni tag `v*` produce l'`.ipa` in automatico. La prossima è la **Fase 2 "Onboarding"**, che avrà un suo piano: le prime tabelle Supabase con RLS, account, profilo, "Crea casa / Entra con un codice".
