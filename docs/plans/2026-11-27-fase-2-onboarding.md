# Fase 2 – Onboarding: piano di lavoro

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Obiettivo:** chi apre l'app per la prima volta:
1. crea un account (email e password), oppure accede;
2. scrive il suo nome;
3. sceglie una foto (facoltativa);
4. crea una casa o ci entra con un codice di 8 caratteri;
5. arriva a una Home provvisoria che mostra nome, casa e codice di invito.

I dati stanno su Supabase, protetti da RLS. Chi esce a metà riprende dal primo passo non completato.

**Architettura:**
- **Database:** tre tabelle (`profiles`, `homes`, `home_members`) con RLS e `GRANT` espliciti. Si crea una casa e ci si entra **solo** tramite due RPC (`create_home`, `join_home`). Sono funzioni `security invoker` nello schema `public` che chiamano funzioni `security definer` nello schema non esposto `private`. Le foto vanno in un bucket privato `avatars`.
- **App:** un `OnboardingController` (`ChangeNotifier`) calcola il passo corrente dallo stato (sessione, profilo, casa) e `CasaApp` mostra la schermata giusta. Le schermate dipendono da interfacce di repository (`AuthRepository`, `ProfileRepository`, `HomeRepository`): nei test si usano dei *fake*, nell'app le implementazioni Supabase.

**Tecnologie:**
- `supabase_flutter` **2.18.3**, la v2 stabile. La v3 è ancora solo `3.0.0-dev`: la migrazione sarà un piano a parte.
- `image_picker`
- Supabase Postgres 17, Auth e Storage
- MCP Supabase (`execute_sql`, `apply_migration`, `get_advisors`)

**Spec:** [docs/specs/2026-11-27-assistente-casa-design.md](../specs/2026-11-27-assistente-casa-design.md), sezioni 4, 7.2, 7.3 (Profilo, Casa, Membro), 7.4 (Onboarding, Casa e membri) e 7.6 (fase 2).

**Modo di lavorare (dal CLAUDE.md dello sviluppatore):** un passo alla volta, con una spiegazione dopo ogni pezzo e la conferma prima di andare avanti. 👤 indica i passi dello sviluppatore. Per l'SQL si caricano prima le skill `supabase` e `supabase-postgres-best-practices`.

## Vincoli globali

- **Nomi:** le tabelle sono in inglese (`case` è una parola riservata di SQL); le colonne e i testi dell'interfaccia sono in **italiano**.
- **Sicurezza:**
  - RLS **attiva** su ogni tabella;
  - `GRANT` espliciti solo a `authenticated`, e `revoke all` da `anon`;
  - niente policy di `insert`/`update`/`delete` su `homes` e `home_members`: si scrive solo tramite RPC;
  - ogni funzione `security definer` sta in `private`, ha `set search_path = ''` e controlla `auth.uid()`;
  - `get_advisors(security)` senza errori.
- **Regole del dominio:**
  - una sola casa per utente (`unique(user_id)` in `home_members`);
  - codice di invito di **8 caratteri** dall'alfabeto `ABCDEFGHJKLMNPQRSTUVWXYZ23456789` (niente `0/O/1/I`), generato con `extensions.gen_random_bytes`;
  - nome della persona e nome della casa: da 1 a 50 caratteri, senza spazi iniziali e finali;
  - password di almeno **8** caratteri;
  - conferma dell'email **disattivata** (spec 7.2).
- **Ruoli:** `proprietario` per chi crea la casa, `membro` per chi entra con il codice.
- **Foto:** bucket `avatars` **privato**, file `<user_id>/avatar.<jpg|png|webp>`, massimo 5 MB. Si mostrano con URL firmati.
- **Migrazioni:** i file stanno in `supabase/migrations/`, mentre i test SQL stanno in `supabase/tests/` e girano dentro `begin … rollback`. Si itera con `execute_sql` (migrazione + test in una transazione annullata) e si usa `apply_migration` **solo** quando il test è verde.
- **Dati:** in `order()` si scrive sempre `ascending:` in modo esplicito, per preparare la v3. Nessun dato personale nella repo; i commit usano l'email noreply.
- **Messaggi di errore in italiano**, sempre gli stessi:

  | Situazione | Messaggio |
  |---|---|
  | credenziali sbagliate | "Email o password non corretti" |
  | email già registrata | "Esiste già un account con questa email" |
  | password corta | "La password deve avere almeno 8 caratteri" |
  | email non valida | "Inserisci un'email valida" |
  | nome vuoto | "Inserisci il tuo nome" |
  | nome della casa vuoto | "Inserisci il nome della casa" |
  | codice di 8 caratteri sbagliato o inesistente | "Codice non valido" |
  | l'utente ha già una casa | "Fai già parte di una casa" |
  | rete assente | "Nessuna connessione" |
  | qualsiasi altro errore | "Qualcosa è andato storto, riprova" |

## Possibili problemi da controllare

1. **Un utente vede o modifica i dati di un'altra casa:** profilo, casa, membri o foto. I test SQL lo coprono con due case e tre utenti (Task 2 e 3).
2. **Codice provato a caso:** un utente estraneo che prova un codice deve ricevere solo "Codice non valido", senza capire se la casa esiste, e senza poter leggere `homes` per trovare i codici. Va testato (Task 2).
3. **Uscita a metà onboarding:** il controller deve riprendere dal primo passo non completato. Se ci si registra e si chiude l'app prima del nome, alla riapertura si va al passo del nome. Va testato (Task 5).
4. **Doppio tocco sui pulsanti** ("Crea casa", "Registrati"): niente doppie richieste. Il pulsante è disabilitato mentre la richiesta è in corso. Va testato (Task 6 e 7).
5. **Rete assente o errore del server:** l'app non deve andare in crash. Deve restare sulla stessa schermata e mostrare il messaggio. Va testato con un fake che lancia un'eccezione (Task 5).

---

### Task 0: Pulizia (i minori rimandati dalle Fasi 0 e 1)

**File:**
- Modifica: `.github/workflows/ios.yml`, `.github/workflows/ci.yml`
- Modifica: `README.md`, `.gitignore`, `.mcp.json`
- Modifica: `docs/specs/2026-11-27-assistente-casa-design.md`, `docs/plans/2026-11-27-fase-0-preparazione.md`

- [ ] **Passo 1: `ios.yml`**
  - permessi del workflow `contents: read`;
  - `persist-credentials: false` sul checkout;
  - il passo `gh release upload` va in un secondo job `release` (`needs: ipa`, `if: github.ref_type == 'tag'`, `permissions: contents: write`) che scarica l'artifact `casa-ipa`;
  - `REF_NAME` passato via `env`;
  - sui tag, il job fallisce se `v$VERSION` è diverso da `$GITHUB_REF_NAME`.
- [ ] **Passo 2: `ci.yml`** → aggiungere `permissions: contents: read` e `concurrency: { group: ci-${{ github.ref }}, cancel-in-progress: true }`.
- [ ] **Passo 3: README**
  - nuova sezione **iOS**: "Run workflow" oppure `gh workflow run ios.yml`, poi `gh run download -n casa-ipa`, poi Sideloadly, con il rinnovo ogni 7 giorni;
  - nella sezione Android: il file `%USERPROFILE%\.android\debug.keystore` e il consiglio di farne un backup.
- [ ] **Passo 4: varie**
  - `.gitignore`: aggiungere `.env`, `*.env` e `env/*`, mantenendo `!env/*.example.json`;
  - `.mcp.json`: aggiungere la riga vuota finale;
  - nella spec (§4) e nel piano della Fase 0, "chiave *anon*" / `SUPABASE_ANON_KEY` diventa "chiave *publishable*" / `SUPABASE_PUBLISHABLE_KEY`.
- [ ] **Passo 5: verifica**
  - `git check-ignore env/dev.json .env` → stampa tutti e due;
  - `bash tool/ci/check_supabase_vars_test.sh` → 5 ok;
  - push e poi `gh workflow run ios.yml` → ✓ verde.
- [ ] **Passo 6: commit** `chore: pulizia dei punti minori delle fasi 0 e 1`

---

### Task 1 👤: Impostazioni di Supabase Auth

**File:** nessuno. Tutto si fa nel pannello di Supabase, con la guida di Claude.

- [ ] **Passo 1 👤:** Authentication → Sign In / Providers → **Email**:
  - **Confirm email = OFF**;
  - **Minimum password length = 8**;
  - salva.
- [ ] **Passo 2: verifica** con `execute_sql`, in modo indiretto: nel Task 8, la registrazione dall'app deve restituire subito una sessione.

---

### Task 2: Tabelle, RLS e RPC della casa (TDD con test SQL)

**File:**
- Test: `supabase/tests/onboarding_test.sql`
- Crea: `supabase/migrations/20261127120000_onboarding.sql`

**Interfacce:**
- **Tabelle:**
  - `public.profiles(id uuid pk → auth.users on delete cascade, nome text not null check 1–50 caratteri senza spazi ai bordi, foto_path text null, creato_il timestamptz not null default now())`
  - `public.homes(id uuid pk default gen_random_uuid(), nome text not null check 1–50, codice_invito text not null unique check ~ '^[A-HJ-NP-Z2-9]{8}$', creata_da uuid not null → auth.users, creata_il timestamptz not null default now())`
  - `public.home_members(home_id uuid → homes on delete cascade, user_id uuid unique → auth.users on delete cascade, ruolo text not null check in ('proprietario','membro'), entrato_il timestamptz not null default now(), primary key(home_id, user_id))`
- **Funzioni:**
  - `private.my_home_id() returns uuid`: `security definer`, `stable`, restituisce la casa di `auth.uid()`;
  - `private.new_invite_code() returns text`;
  - `public.create_home(p_nome text) returns public.homes`: `security invoker`, chiama `private.create_home_impl`;
  - `public.join_home(p_codice text) returns public.homes`: `security invoker`, chiama `private.join_home_impl`.
- **Errori RPC** (`raise exception` con `errcode 'P0001'` e un messaggio fisso):
  - `'CODICE_NON_VALIDO'`
  - `'HAI_GIA_UNA_CASA'`
  - `'NOME_CASA_NON_VALIDO'`
  - `'NON_AUTENTICATO'`

  Il Task 4 li traduce nei messaggi italiani.
- **Policy:**
  - `profiles`: select se `id = auth.uid()` **oppure** l'utente è nella stessa casa; insert e update solo se `id = auth.uid()` (update con `using` + `with check`);
  - `homes`: select se `id = private.my_home_id()`;
  - `home_members`: select se `home_id = private.my_home_id()`.
- **Grant:**
  - `authenticated`: `select, insert, update` su `profiles`, `select` su `homes` e `home_members`, `execute` sulle due RPC, `usage` sullo schema `private` ed `execute` solo sulle funzioni `private` usate dalle RPC e dalle policy;
  - `anon` e `public`: nessun permesso.
- **Codice d'invito:** le RPC lo generano con un ciclo che riprova se il codice esiste già.

- [ ] **Passo 1: scrivere il test SQL**

  Il test crea in `auth.users` tre utenti finti (A, B, C) e simula ciascuno con `set local role authenticated` + `set local request.jwt.claims`. Le verifiche sono blocchi `do $$ … $$` che fanno `raise exception 'FAIL: …'` se qualcosa non va, e il test finisce con `select 'OK'`. Casi:
  1. A crea "Casa Rossi" → riceve una riga con un codice di 8 caratteri dell'alfabeto, ed è `proprietario`.
  2. A chiama di nuovo `create_home` → `HAI_GIA_UNA_CASA`.
  3. B chiama `join_home` con un codice sbagliato → `CODICE_NON_VALIDO`.
  4. B chiama `join_home` con il codice di A **scritto in minuscolo e con spazi ai bordi** → entra come `membro`.
  5. C crea "Casa Bianchi" → C **non** vede la casa di A (`select` da `homes` → 0 righe) e nemmeno i suoi membri né il profilo di A.
  6. B vede il profilo di A, perché sono nella stessa casa.
  7. B prova `update profiles set nome='X' where id = A` → 0 righe modificate.
  8. B prova `insert into home_members` direttamente → errore di permesso.
  9. `anon` prova `select from homes` → errore di permesso.
  10. `create_home('   ')` → `NOME_CASA_NON_VALIDO`.

  Per la parte "profili", ogni utente inserisce prima il proprio profilo.
- [ ] **Passo 2: verificare che fallisca**

  Lancia il test con `execute_sql` dentro `begin; <test>; rollback;`.
  Risultato atteso: errore `relation "public.profiles" does not exist`.
- [ ] **Passo 3: scrivere la migrazione** in `supabase/migrations/20261127120000_onboarding.sql`.
- [ ] **Passo 4: verificare che passi**

  Lancia con `execute_sql` la transazione `begin; <migrazione>; <test>; rollback;`.
  Risultato atteso: `OK`.
- [ ] **Passo 5: applicare la migrazione**

  Usa `apply_migration` con nome `onboarding` e il contenuto del file. Poi `execute_sql` con `begin; <test>; rollback;` → `OK`.
- [ ] **Passo 6: controllare gli advisor**

  `get_advisors(security)` → nessun errore (eventuali avvisi vanno valutati e segnati nel registro), poi `get_advisors(performance)`.
- [ ] **Passo 7: commit** `feat(db): profili, case, membri con RLS e RPC create_home/join_home`

---

### Task 3: Foto del profilo (Storage)

**File:**
- Test: `supabase/tests/avatars_test.sql`
- Crea: `supabase/migrations/20261127120100_avatars.sql`

**Interfacce:**
- Bucket `avatars`: `public = false`, `file_size_limit = 5242880`, `allowed_mime_types = {image/jpeg, image/png, image/webp}`.
- Policy su `storage.objects` per `bucket_id = 'avatars'`:
  - insert, update e select se `(storage.foldername(name))[1] = auth.uid()::text`;
  - select anche se la cartella appartiene a un membro della stessa casa.

  Insert, select **e** update servono tutti e tre: senza update la sostituzione della foto (upsert) fallisce senza errori.

- [ ] **Passo 1: scrivere il test**

  Con gli utenti A, B e C del Task 2 (A e B nella stessa casa):
  - A inserisce `storage.objects(bucket_id='avatars', name='<A>/avatar.jpg')` → ok;
  - A inserisce in `'<B>/avatar.jpg'` → errore;
  - B vede l'oggetto di A;
  - C **non** lo vede.
- [ ] **Passo 2:** verificare che fallisca (il bucket non esiste).
- [ ] **Passo 3:** scrivere la migrazione.
- [ ] **Passo 4:** verificare che passi (`begin; migrazione; test; rollback`).
- [ ] **Passo 5:** `apply_migration` con nome `avatars`, poi rilanciare il test → `OK`, poi `get_advisors(security)`.
- [ ] **Passo 6: commit** `feat(storage): bucket avatars privato con policy per casa`

---

### Task 4: Modelli ed errori in Dart

**File:**
- Crea: `lib/core/app_exception.dart`, `lib/profile/profile.dart`, `lib/home/home.dart`
- Test: `test/core/app_exception_test.dart`, `test/profile/profile_test.dart`, `test/home/home_test.dart`

**Interfacce:**
- `class AppException implements Exception { const AppException(this.messaggio); final String messaggio; static const nessunaConnessione = AppException('Nessuna connessione'); }`
- `factory AppException.fromAuthCode(String? code)`:
  - `invalid_credentials` → "Email o password non corretti"
  - `user_already_exists` o `email_exists` → "Esiste già un account con questa email"
  - `weak_password` → "La password deve avere almeno 8 caratteri"
  - qualsiasi altro codice → "Qualcosa è andato storto, riprova"
- `factory AppException.fromRpcMessage(String message)`:
  - `CODICE_NON_VALIDO` → "Codice non valido"
  - `HAI_GIA_UNA_CASA` → "Fai già parte di una casa"
  - `NOME_CASA_NON_VALIDO` → "Inserisci il nome della casa"
  - qualsiasi altro messaggio → "Qualcosa è andato storto, riprova"
- `class Profile { final String id; final String nome; final String? fotoPath; factory Profile.fromJson(Map<String, dynamic>) }`
- `class Home { final String id; final String nome; final String codiceInvito; factory Home.fromJson(Map<String, dynamic>) }`

- [ ] **Passo 1: test.**
  - `AppException.fromAuthCode('invalid_credentials').messaggio == 'Email o password non corretti'`, e un test per ogni altra riga di `fromAuthCode` e `fromRpcMessage`;
  - `Profile.fromJson({'id':'u1','nome':'Danila','foto_path':null})` ha i campi corretti;
  - `Home.fromJson({'id':'h1','nome':'Casa Rossi','codice_invito':'ABCD2345', ...})` ha i campi corretti.
- [ ] **Passo 2:** `flutter test test/core test/profile test/home` → FAIL (i file non esistono).
- [ ] **Passo 3:** implementare.
- [ ] **Passo 4:** `flutter test` → tutti verdi, e `flutter analyze` → nessun problema.
- [ ] **Passo 5: commit** `feat: modelli Profile e Home ed errori in italiano`

---

### Task 5: Repository e OnboardingController (TDD con fake)

**File:**
- Crea:
  - `lib/auth/auth_repository.dart` (interfaccia + `SupabaseAuthRepository`)
  - `lib/profile/profile_repository.dart` (interfaccia + `SupabaseProfileRepository`)
  - `lib/home/home_repository.dart` (interfaccia + `SupabaseHomeRepository`)
  - `lib/onboarding/onboarding_controller.dart`
- Test: `test/onboarding/onboarding_controller_test.dart`, `test/fakes.dart`

**Interfacce:**
- ```dart
  abstract interface class AuthRepository {
    String? get currentUserId;
    Future<void> signUp({required String email, required String password});
    Future<void> signIn({required String email, required String password});
    Future<void> signOut();
  }

  abstract interface class ProfileRepository {
    Future<Profile?> getMine();
    Future<Profile> saveMine({required String nome, Uint8List? foto, String? estensioneFoto});
    Future<String?> fotoUrl(String fotoPath); // URL firmato valido 1 ora
  }

  abstract interface class HomeRepository {
    Future<Home?> getMine();
    Future<Home> create(String nome);   // rpc create_home
    Future<Home> join(String codice);   // rpc join_home
  }
  ```
- Le implementazioni Supabase:
  - traducono `AuthException`, `PostgrestException` e `StorageException` in `AppException` (Task 4);
  - traducono `SocketException` / `ClientException` in "Nessuna connessione".
- ```dart
  enum OnboardingStep { caricamento, benvenuto, account, nome, foto, casa, completato }

  class OnboardingController extends ChangeNotifier {
    OnboardingController({required AuthRepository auth, required ProfileRepository profiles, required HomeRepository homes});
    OnboardingStep get step;
    bool get occupato;
    String? get errore;
    Profile? get profilo;
    Home? get casa;
    String? get nomeInBozza;
    Future<void> avvia();
    void vaiAdAccount();
    Future<void> registrati(String email, String password);
    Future<void> accedi(String email, String password);
    void impostaNome(String nome);
    Future<void> salvaProfilo({Uint8List? foto, String? estensioneFoto});
    Future<void> creaCasa(String nome);
    Future<void> entraConCodice(String codice);
    Future<void> esci();
  }
  ```
- **Regole del passo** (calcolate in `avvia()` e dopo ogni operazione riuscita):
  - nessun utente → `benvenuto`
  - utente senza profilo → `nome`
  - profilo senza casa → `casa`
  - tutto presente → `completato`
- **Ordine:** `impostaNome` porta a `foto` senza salvare niente; il profilo si salva in `salvaProfilo`. Per questo chi esce dopo il nome riparte dal nome.
- **Mentre un'operazione è in corso:** `occupato = true`, e una seconda chiamata viene ignorata. In caso di errore: `errore = messaggio`, il passo non cambia e `occupato = false`.

- [ ] **Passo 1: fake.** In `test/fakes.dart`: `FakeAuthRepository`, `FakeProfileRepository` e `FakeHomeRepository`, configurabili con stato iniziale, contatore delle chiamate ed eccezione da lanciare.
- [ ] **Passo 2: test**, uno per ciascuno di questi casi:
  - `avvia senza utente → benvenuto`
  - `avvia con utente senza profilo → nome` (Possibili problemi 3)
  - `avvia con profilo senza casa → casa`
  - `avvia con profilo e casa → completato`
  - `registrati ok → nome`
  - `accedi ok con profilo e casa già esistenti → completato`
  - `registrati con errore → errore impostato, passo invariato, occupato false` (Possibili problemi 5)
  - `impostaNome → foto, saveMine non chiamato`
  - `salvaProfilo → casa, saveMine chiamato una volta con il nome in bozza`
  - `creaCasa chiamato due volte di seguito → una sola chiamata al repository` (Possibili problemi 4)
  - `entraConCodice con AppException('Codice non valido') → errore, resta su casa`
  - `esci → benvenuto, profilo e casa null`
- [ ] **Passo 3:** `flutter test test/onboarding` → FAIL.
- [ ] **Passo 4: implementare** il controller e le tre implementazioni Supabase. Le implementazioni non hanno test unitari: si verificano nel Task 8. Dettagli:
  - `SupabaseProfileRepository.saveMine` carica la foto con `upsert: true` su `<uid>/avatar.<est>` e poi fa `upsert` su `profiles`;
  - `fotoUrl` usa `createSignedUrl(path, 3600)`.
- [ ] **Passo 5:** `flutter test` e `flutter analyze` → tutto verde.
- [ ] **Passo 6: commit** `feat: repository Supabase e OnboardingController`

---

### Task 6: Schermate Benvenuto e Account

**File:**
- Crea: `lib/onboarding/welcome_screen.dart`, `lib/onboarding/account_screen.dart`, `lib/core/validators.dart`
- Test: `test/core/validators_test.dart`, `test/onboarding/account_screen_test.dart`

**Interfacce:**
- `String? validaEmail(String? v)`: deve contenere `@` e un `.` dopo la `@`, altrimenti "Inserisci un'email valida".
- `String? validaPassword(String? v)`: almeno 8 caratteri.
- `String? validaNome(String? v)`, dopo il `trim`:
  - vuoto → "Inserisci il tuo nome";
  - più di 50 caratteri → "Massimo 50 caratteri".
- `String? validaNomeCasa(String? v)`: come `validaNome`, ma con il messaggio "Inserisci il nome della casa".
- `String normalizzaCodice(String v)` + `String? validaCodice(String? v)`: dopo trim e maiuscolo, deve corrispondere a `^[A-HJ-NP-Z2-9]{8}$`, altrimenti "Codice non valido".
- `WelcomeScreen({required VoidCallback onInizia})`: titolo "Benvenuto in Casa", pulsante "Inizia".
- `AccountScreen({required OnboardingController controller})`:
  - due modalità, "Crea account" e "Accedi", cambiate con un `SegmentedButton`;
  - campi Email e Password, con la password nascosta;
  - pulsante principale "Registrati" oppure "Accedi", disabilitato quando `controller.occupato`;
  - mostra `controller.errore`.

- [ ] **Passo 1: test.**
  - Validatori: un caso per ogni messaggio, più `normalizzaCodice(' abcd2345 ') == 'ABCD2345'` e `validaCodice('ABCD0345')` → "Codice non valido" (lo `0` non è ammesso).
  - `AccountScreen`:
    - con email vuota, toccare "Registrati" mostra "Inserisci un'email valida" e `signUp` non viene chiamato;
    - con dati validi `signUp` viene chiamato una volta;
    - con `occupato` il pulsante è disabilitato;
    - con un errore nel controller il testo dell'errore è visibile.
- [ ] **Passo 2:** FAIL.
- [ ] **Passo 3:** implementare.
- [ ] **Passo 4:** test verdi e analyze pulito.
- [ ] **Passo 5: commit** `feat: schermate benvenuto e account`

---

### Task 7: Schermate Nome, Foto e Casa

**File:**
- Crea: `lib/onboarding/name_screen.dart`, `lib/onboarding/photo_screen.dart`, `lib/onboarding/home_choice_screen.dart`
- Modifica: `pubspec.yaml` (`flutter pub add image_picker`), `ios/Runner/Info.plist` (`NSPhotoLibraryUsageDescription` = "Serve per scegliere la foto del tuo profilo.")
- Test: `test/onboarding/name_screen_test.dart`, `test/onboarding/home_choice_screen_test.dart`, `test/onboarding/photo_screen_test.dart`

**Interfacce:**
- `NameScreen({required OnboardingController controller})`: campo "Il tuo nome" e pulsante "Avanti", che chiama `impostaNome`.
- `PhotoScreen({required OnboardingController controller, required Future<XFile?> Function() scegliFoto})`:
  - pulsanti "Scegli una foto" e "Salta";
  - l'anteprima della foto scelta;
  - pulsante "Continua", che chiama `salvaProfilo` con i byte e l'estensione della foto;
  - `scegliFoto` viene iniettato, così nei test non si apre la galleria; nell'app è `ImagePicker().pickImage(source: gallery, maxWidth: 512, imageQuality: 80)`.
- `HomeChoiceScreen({required OnboardingController controller})`:
  - due schede: "Crea casa" (campo "Nome della casa") ed "Entra con un codice" (campo "Codice", 8 caratteri, maiuscolo automatico);
  - i pulsanti sono disabilitati quando `occupato`;
  - mostra `controller.errore`.

- [ ] **Passo 1: test.**
  - `NameScreen`: con il nome vuoto compare "Inserisci il tuo nome"; con "  Danila " viene chiamato `impostaNome('Danila')`.
  - `PhotoScreen`: "Salta" chiama `saveMine` con `foto == null`; con il fake `scegliFoto` l'anteprima è visibile e "Continua" passa i byte.
  - `HomeChoiceScreen`:
    - "Crea casa" con il nome vuoto → "Inserisci il nome della casa";
    - con "Casa Rossi" → `create('Casa Rossi')`;
    - il codice "abcd2345" viene inviato come `join('ABCD2345')`;
    - un tocco doppio veloce su "Crea casa" produce una sola chiamata.
- [ ] **Passo 2:** FAIL.
- [ ] **Passo 3:** implementare. Poi `flutter pub add image_picker` e aggiungere la chiave in `Info.plist`.
- [ ] **Passo 4:** test verdi e analyze pulito.
- [ ] **Passo 5: commit** `feat: schermate nome, foto e scelta della casa`

---

### Task 8: Collegare tutto in CasaApp + Home provvisoria + prova completa

**File:**
- Modifica: `lib/app.dart`, `lib/main.dart`, `test/app_test.dart`
- Crea: `lib/home/home_page.dart`

**Interfacce:**
- `CasaApp({super.key, required bool supabaseConfigured, OnboardingController? controller})`:
  - se Supabase non è configurato → la schermata attuale "Supabase non configurato";
  - altrimenti, con `ListenableBuilder` sul controller, la schermata del passo corrente: `caricamento` → indicatore di caricamento, …, `completato` → `HomePage`.
- `HomePage({required OnboardingController controller, required Future<String?> Function(String) fotoUrl})`:
  - "Ciao, {nome}!", con l'avatar se c'è;
  - "Casa: {nome casa}" e "Codice invito: {codice}", con un pulsante "Copia";
  - pulsante "Esci", che chiama `esci`.
- `main()` crea il controller con i repository Supabase e chiama `avvia()`.

- [ ] **Passo 1: test.**
  - `app_test.dart`: i 3 test esistenti restano.
  - Nuovi test con un controller fatto di fake:
    - `step=benvenuto` mostra "Benvenuto in Casa";
    - `step=completato` mostra "Ciao, Danila!" e "Codice invito: ABCD2345";
    - toccare "Esci" porta a "Benvenuto in Casa".
- [ ] **Passo 2:** FAIL.
- [ ] **Passo 3:** implementare.
- [ ] **Passo 4:** `flutter test` e `flutter analyze` → tutto verde.
- [ ] **Passo 5: prova completa in Chrome**

  Avvia con `flutter run -d web-server --web-port 8080 --dart-define-from-file=env/dev.json`. Poi:
  1. **👤 Account 1** (la tua email vera, oppure una tua email di prova): registrati → nome → foto → "Crea casa" → la Home mostra il nome, la casa e il codice.
  2. **Ricarica la pagina** → si torna direttamente alla Home, perché la sessione è ricordata.
  3. "Esci" → di nuovo il benvenuto.
  4. **Account 2** (un'altra email di prova dello sviluppatore): registrati → nome → "Salta" → "Entra con un codice", prima con un codice sbagliato ("Codice non valido") e poi con quello giusto → la Home mostra la stessa casa.
  5. **Verifica nel database** con `execute_sql`: `select count(*) from home_members` → 2, con ruoli `proprietario` e `membro`.

  👤 Le password le scrive solo lo sviluppatore.
- [ ] **Passo 6: commit** `feat: onboarding completo e home provvisoria`

---

### Task 9: Release v0.2.0 e prova sui telefoni

- [ ] **Passo 1:** in `pubspec.yaml` `version: 0.2.0+2`, commit `chore: versione 0.2.0` e push.
- [ ] **Passo 2:** `flutter build apk --release --dart-define-from-file=env/dev.json`, poi installalo sull'emulatore `Pixel_9`, apri l'app e accedi con l'account 2 → si vede la Home.
- [ ] **Passo 3:** `gh release create v0.2.0 casa-0.2.0.apk --title "Casa 0.2.0" --notes …`, con le note in italiano: account, profilo, casa e codice di invito. Poi `gh run watch` sulla build iOS del tag → verde, e `gh release view v0.2.0` → allegati APK e `.ipa`.
- [ ] **Passo 4 👤:** installa sull'iPhone con Sideloadly `casa-0.2.0.ipa` e accedi con l'account 1 → si vede la Home. Prova anche la scelta della foto dalla galleria: deve comparire la richiesta di permesso con il testo italiano.

---

**Fine della Fase 2:** chi installa l'app può creare un account, un profilo e una casa, oppure entrarci con un codice, e i dati sono protetti da RLS. La prossima è la **Fase 3 "Spese e Dashboard"**.
