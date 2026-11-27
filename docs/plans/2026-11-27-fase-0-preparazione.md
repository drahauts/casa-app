# Fase 0 – Preparazione: piano di lavoro

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Obiettivo:** avere una repo GitHub pubblica con un'app Flutter minima che parte in Chrome, viene verificata da GitHub Actions ed è pronta a collegarsi a Supabase.

**Architettura:** un solo progetto Flutter (piattaforme `ios`, `android` e `web`) nella cartella `danila_project`. La configurazione di Supabase arriva da fuori con `--dart-define-from-file`: nel codice non c'è nessun valore. Un workflow di CI su Ubuntu lancia `flutter analyze` e `flutter test` a ogni push.

**Tecnologie:** Flutter 3.47.5 (stable) · Dart 3.13.4 · `supabase_flutter` · GitHub CLI (`gh`) · GitHub Actions.

**Spec:** [docs/specs/2026-11-27-assistente-casa-design.md](../specs/2026-11-27-assistente-casa-design.md), sezioni 4, 5, 7.1 e 7.6 (fase 0).

**Modo di lavorare (dal CLAUDE.md dello sviluppatore):** ogni passo si fa **uno alla volta**. Dopo ogni pezzo di codice si spiega cosa fa e perché, e si **aspetta la conferma** dello sviluppatore prima di andare avanti. I passi segnati con 👤 li fa **lo sviluppatore**, perché richiedono il suo login o una password.

## Vincoli globali

- Repo GitHub **pubblica**, chiamata `casa-app`. Il pacchetto Dart si chiama `casa`.
- Piattaforme Flutter: **`ios,web,android`**, senza desktop. (Android aggiunto il 27/11 per il padre dello sviluppatore.)
- Versione Flutter in CI: **3.47.5**, canale `stable`, la stessa del PC.
- **Nessun segreto e nessun dato personale nella repo.** `env/dev.json` è in `.gitignore`. La password del database Supabase non va mai in un file del progetto.
- Nell'app vanno solo `SUPABASE_URL` e `SUPABASE_PUBLISHABLE_KEY`, che sono pubbliche per natura.
- Lingua dell'interfaccia: italiano.
- Org iOS: `io.github.<login>`, con il login GitHub scritto in minuscolo e senza trattini (`-`) né altri caratteri diversi da lettere e numeri.

## Possibili problemi da controllare

1. **Segreti pubblicati per errore:** `env/dev.json` non deve mai entrare in un commit. Va verificato con `git check-ignore` prima del primo push (Task 3).
2. **App avviata senza configurazione** (la CI, o chiunque cloni la repo pubblica): non deve andare in crash. Deve mostrare "Supabase non configurato". C'è un test apposta (Task 4).
3. **Versione di Flutter diversa** tra PC e CI: un'analisi può passare sul PC e fallire in CI. Per questo la versione è fissata nel workflow (Task 3).
4. **Login GitHub con trattini o maiuscole:** un org iOS non valido farebbe fallire `flutter create` o la futura build iOS. Va normalizzato (Task 1).
5. **Fine riga Windows (CRLF)** che sporcano i diff o confondono la CI: si aggiunge `.gitattributes` con `* text=auto eol=lf` (Task 2).

---

### Task 1: Strumenti e accesso a GitHub

**File:** nessuno.

**Interfacce:**
- Produce: `gh` installato e autenticato, e il valore `<org>` (es. `io.github.mariorossi`) usato nel Task 2.

- [ ] **Passo 1: installare GitHub CLI**

  Esegui: `winget install --id GitHub.cli -e --accept-source-agreements --accept-package-agreements`
  Risultato atteso: "Successfully installed". Poi apri un terminale nuovo, così il PATH si aggiorna.

- [ ] **Passo 2 👤: login su GitHub (lo fa lo sviluppatore)**

  Esegui in un terminale: `gh auth login` e scegli GitHub.com → HTTPS → "Login with a web browser". Conferma nel browser.
  Verifica: `gh auth status` deve mostrare "Logged in to github.com".

- [ ] **Passo 3: ricavare l'org iOS**

  Esegui: `gh api user --jq .login`
  `<org>` = `io.github.` + il login in minuscolo, tenendo solo lettere e numeri. Va annotato per il Task 2.

---

### Task 2: Progetto Flutter minimo e repo git locale

**File:**
- Crea (con `flutter create`): `pubspec.yaml`, `lib/`, `ios/`, `android/`, `web/`, `test/`, `analysis_options.yaml`, `.gitignore`
- Crea: `lib/app.dart`, `.gitattributes`, `README.md`
- Modifica: `lib/main.dart`, `.gitignore`
- Elimina: `test/widget_test.dart` (il test del contatore di esempio)
- Test: `test/app_test.dart`

**Interfacce:**
- Consuma: `<org>` dal Task 1.
- Produce: `class CasaApp extends StatelessWidget` in `lib/app.dart`, con il costruttore `const CasaApp({super.key, required this.supabaseConfigured})` e il campo `final bool supabaseConfigured`. Mostra uno `Scaffold` con `AppBar` dal titolo `'Casa'` e, nel corpo, un testo di stato (vedi Task 4).

- [ ] **Passo 1: creare il progetto**

  Esegui nella cartella `danila_project`: `flutter create --org <org> --project-name casa --platforms ios,web,android .`
  Risultato atteso: "All done!". La cartella `docs/` resta intatta.

- [ ] **Passo 2: scrivere il test che fallisce**

  Elimina `test/widget_test.dart`. Crea `test/app_test.dart`:

  ```dart
  testWidgets('CasaApp mostra il titolo Casa', (tester) async {
    await tester.pumpWidget(const CasaApp(supabaseConfigured: false));
    expect(find.text('Casa'), findsOneWidget);
  });
  ```

- [ ] **Passo 3: verificare che fallisca**

  Esegui: `flutter test test/app_test.dart`
  Risultato atteso: FAIL perché `CasaApp` non esiste ancora (errore di compilazione).

- [ ] **Passo 4: implementare `CasaApp` in `lib/app.dart`**

  `MaterialApp` con `title: 'Casa'`, `useMaterial3` predefinito e `home` uno `Scaffold(appBar: AppBar(title: Text('Casa')))`. Per ora il corpo è vuoto: lo stato arriva nel Task 4. In `lib/main.dart` rimane solo `runApp(const CasaApp(supabaseConfigured: false))`.

- [ ] **Passo 5: verificare che passi, e controllo statico**

  Esegui: `flutter test` e poi `flutter analyze`
  Risultato atteso: "All tests passed!" e "No issues found!".

- [ ] **Passo 6: prova a occhio in Chrome**

  Esegui: `flutter run -d chrome`
  Risultato atteso: si apre Chrome con la barra "Casa".

- [ ] **Passo 7: file di contorno**

  - `.gitattributes`: `* text=auto eol=lf`
  - `.gitignore`: aggiungere `env/*.json` e `!env/*.example.json`
  - `README.md` in italiano: cos'è l'app, un link alla spec e i comandi `flutter run -d chrome --dart-define-from-file=env/dev.json` e `flutter test`.

- [ ] **Passo 8: git init e primo commit**

  ```bash
  git init -b main
  git add .
  git commit -m "chore: progetto Flutter iniziale e documento di progetto"
  ```

---

### Task 3: Repo pubblica su GitHub e CI

**File:**
- Crea: `.github/workflows/ci.yml`

**Interfacce:**
- Consuma: la repo git del Task 2 e `gh` autenticato dal Task 1.
- Produce: la repo `https://github.com/<login>/casa-app` (pubblica) e il workflow `CI`, che i task futuri estenderanno (Fase 1: job iOS su macOS).

- [ ] **Passo 1: scrivere il workflow `ci.yml`**

  Trigger: `push` su `main` e `pull_request`. Un job `test` su `ubuntu-latest` con questi passi:
  1. `actions/checkout`
  2. `subosito/flutter-action` con `flutter-version: 3.47.5` e `channel: stable`
  3. `flutter pub get`
  4. `flutter analyze`
  5. `flutter test`

- [ ] **Passo 2: controllo anti-segreti prima di pubblicare**

  Esegui: `git ls-files` (l'elenco non deve contenere `env/dev.json` né file `.env`) e `git check-ignore env/dev.json` (deve stampare `env/dev.json`).

- [ ] **Passo 3: commit del workflow**

  ```bash
  git add .github/workflows/ci.yml
  git commit -m "ci: analyze e test a ogni push"
  ```

- [ ] **Passo 4: creare la repo pubblica e fare il push**

  Esegui: `gh repo create casa-app --public --source . --remote origin --push --description "Assistente di casa in Flutter"`
  Risultato atteso: l'URL della repo stampato a schermo.

- [ ] **Passo 5: verificare la CI**

  Esegui: `gh run watch` (oppure `gh run list --limit 1`)
  Risultato atteso: il workflow `CI` è ✓ verde.

---

### Task 4: Progetto Supabase e configurazione dell'app

**File:**
- Crea: `lib/config/supabase_config.dart`, `env/dev.example.json`
- Crea, **solo in locale e ignorato da git**: `env/dev.json`
- Modifica: `lib/main.dart`, `lib/app.dart`, `pubspec.yaml` (con `flutter pub add`)
- Test: `test/supabase_config_test.dart`, `test/app_test.dart`

**Interfacce:**
- Consuma: `CasaApp` dal Task 2.
- Produce: `abstract final class SupabaseConfig` in `lib/config/supabase_config.dart`, con:
  - `static const String url = String.fromEnvironment('SUPABASE_URL');`
  - `static const String publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');`
  - `static bool get isConfigured` (vero se tutti e due non sono vuoti)

  Le fasi successive leggeranno Supabase con `Supabase.instance.client`.

- [ ] **Passo 1 👤: creare il progetto Supabase (lo fa lo sviluppatore)**

  Su supabase.com: crea l'account (se non c'è) e poi un **New project**:
  - nome `casa`
  - regione **Central EU (Frankfurt)**
  - **password del database generata e salvata nell'app Password di iPhone**, mai in un file del progetto.

  Poi, da Project Settings → API, copia `Project URL` e la chiave *publishable* (`sb_publishable_…`).

- [ ] **Passo 2: file di configurazione**

  - `env/dev.example.json`: `{"SUPABASE_URL": "https://TUO-PROGETTO.supabase.co", "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_LA-TUA-CHIAVE"}`. Va nel commit.
  - `env/dev.json`: gli stessi campi con i valori veri. Lo crea 👤 lo sviluppatore, oppure Claude con i valori che lo sviluppatore incolla in chat (sono pubblici, ma il file resta comunque fuori da git). Verifica: `git check-ignore env/dev.json` stampa il percorso.

- [ ] **Passo 3: scrivere i test che falliscono**

  `test/supabase_config_test.dart`:

  ```dart
  test('senza dart-define Supabase risulta non configurato', () {
    expect(SupabaseConfig.isConfigured, isFalse);
  });
  ```

  In `test/app_test.dart` aggiungi:

  ```dart
  testWidgets('senza configurazione mostra lo stato e non va in crash', (tester) async {
    await tester.pumpWidget(const CasaApp(supabaseConfigured: false));
    expect(find.text('Supabase non configurato'), findsOneWidget);
  });
  testWidgets('con configurazione mostra Supabase collegato', (tester) async {
    await tester.pumpWidget(const CasaApp(supabaseConfigured: true));
    expect(find.text('Supabase configurato ✅'), findsOneWidget);
  });
  ```

- [ ] **Passo 4: verificare che falliscano**

  Esegui: `flutter test`
  Risultato atteso: FAIL perché `SupabaseConfig` non esiste e i testi di stato mancano.

- [ ] **Passo 5: implementare**

  - `flutter pub add supabase_flutter`
  - Creare `SupabaseConfig` come descritto sopra.
  - In `CasaApp`, il corpo mostra al centro `'Supabase configurato ✅'` oppure `'Supabase non configurato'`, a seconda di `supabaseConfigured`.
  - `main()` diventa `async`: chiama `WidgetsFlutterBinding.ensureInitialized()`, poi `Supabase.initialize(url: …, anonKey: …)` **solo se** `SupabaseConfig.isConfigured`, e infine `runApp(CasaApp(supabaseConfigured: SupabaseConfig.isConfigured))`.

- [ ] **Passo 6: verificare test e analisi**

  Esegui: `flutter test` e `flutter analyze`
  Risultato atteso: tutti i test passano e "No issues found!".

- [ ] **Passo 7: prova a occhio con la configurazione vera**

  Esegui: `flutter run -d chrome --dart-define-from-file=env/dev.json`
  Risultato atteso: "Supabase configurato ✅", e nessun errore nella console del browser.

- [ ] **Passo 8: commit e push**

  ```bash
  git status   # env/dev.json NON deve comparire
  git add lib test pubspec.yaml pubspec.lock env/dev.example.json
  git commit -m "feat: configurazione Supabase da dart-define"
  git push
  ```

  Verifica: `gh run watch` → CI verde.

---

**Fine della Fase 0:** la repo pubblica `casa-app` ha la CI verde, l'app parte in Chrome ed è configurata per Supabase. La prossima è la **Fase 1 "Ciao iPhone"**, che avrà un piano a parte: job macOS che crea l'`.ipa` e primo sideloading.
