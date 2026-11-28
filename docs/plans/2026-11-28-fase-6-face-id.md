# Fase 6 – Face ID: piano di lavoro

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Obiettivo:** sull'app iPhone (Face ID) e sull'app Android (impronta o viso) lo sviluppatore può proteggere Casa con lo sblocco del telefono:
1. quando è attivo, l'app chiede lo sblocco **all'apertura** e **quando torna in primo piano**;
2. se la biometria non riesce, si può usare il **codice del telefono**;
3. si attiva o si disattiva con la domanda **"Vuoi usare Face ID?"** alla fine dell'onboarding e con lo **`Switch`** nelle Impostazioni;
4. sul **web** non cambia niente: niente domanda, niente interruttore, la sessione resta ricordata dal browser.

**Architettura:**
- **Biometria dietro un'interfaccia:** `Biometria` (`disponibile()`, `autentica()`) con due implementazioni: `LocalAuthBiometria` (pacchetto `local_auth`) per iOS e Android, `BiometriaAssente` per il web. Nei test si usa `FakeBiometria`.
- **La scelta sta sul telefono, non su Supabase:** `PreferenzeSblocco` (interfaccia) con `SharedPreferencesSblocco` (`SharedPreferencesAsync`, chiave `sblocco_biometrico`). Ogni dispositivo ha la sua (il web non ce l'ha). Fake nei test.
- **Uno `SbloccoController` (`ChangeNotifier`)** decide se l'app è libera o bloccata. Un widget **`CancelloSblocco`** dentro `MaterialApp.builder` (quindi **sopra** il `Navigator`) copre tutta l'app, comprese le schermate aperte sopra (Impostazioni, moduli), e ascolta il ciclo di vita con `AppLifecycleListener`.

**Tecnologie:**
- Flutter 3.47.5, Dart `^3.13.4`
- `local_auth` **3.0.2** (verificato su pub.dev il 28/11/2026: Android SDK 24+, iOS 13.0+, **niente web**; Dart minimo 3.10). Porta con sé `local_auth_android` 2.3.0 e `local_auth_darwin` 2.0.5.
- `shared_preferences` **2.5.6** (API consigliata `SharedPreferencesAsync`; la vecchia `SharedPreferences` sarà deprecata).
- Il kit UI (`lib/ui/kit.dart`).

**Spec:**
- [docs/specs/2026-11-27-assistente-casa-design.md](../specs/2026-11-27-assistente-casa-design.md): §1 punto 6, §2 (Approccio A: "sul web niente Face ID"), §7.1 (i pacchetti con configurazioni per piattaforma si configurano **per iOS e Android nella stessa fase**), §7.2 (Face ID), §7.4 (onboarding, passo 6), §7.5 (Impostazioni: "Face ID on/off"), §7.6 (fase 6).
- [docs/specs/2026-11-27-kit-ui-design.md](../specs/2026-11-27-kit-ui-design.md): §8.5 (`Switch` per "Face ID" nelle Impostazioni, acceso in `primario`), §8.7 (`RigaImpostazione`, onboarding con `SfondoCasa`), §9.

**Modo di lavorare:** lo sviluppatore ha deciso di **andare avanti senza fermarsi** tra un passo e l'altro: niente conferme intermedie, si scrive solo se serve davvero. Esecuzione con superpowers:executing-plans in modalità **Native** + superpowers:test-driven-development, direttamente su `main`, **push dopo ogni task**. 👤 indica i passi dello sviluppatore.

**Le Fasi 3, 4 e 5 vengono prima e sono in corso mentre si scrive questo piano.** Le Impostazioni nascono nella Fase 3 e cambiano nelle Fasi 4 e 5: i nomi presi dal loro codice (`CasaApp`, `SchermataPrincipale`, `ImpostazioniPage`, `test/fakes.dart`, i pulsanti che aprono fotocamera, galleria e PDF) sono quelli visti su `main` il 28/11 e vanno ricontrollati. Il **Task 0** li rilegge dal codice e corregge il piano prima di cominciare.

## Decisioni di chi costruisce (da riportare nel messaggio finale)

1. **Pacchetto:** `local_auth` 3.0.2 con `biometricOnly: false` (così il telefono offre da solo il codice se la biometria non riesce, spec §7.2), `sensitiveTransaction: false` (su Android lo sblocco col viso non chiede un tocco in più) e `persistAcrossBackgrounding: false` (se l'app va in background durante la richiesta, la richiesta si annulla e la rifà il controller al ritorno).
2. **Anche su Android:** la domanda dell'onboarding e l'interruttore ci sono su iPhone **e** su Android (la spec §7.2 prevede l'impronta su Android; il "solo iPhone" di §7.4 diventa "solo app native"). Mai sul web.
3. **Nome mostrato:** "Face ID" su iOS, "Impronta o viso" su Android (`nomeSblocco(TargetPlatform)`).
4. **Dove si salva:** sul telefono (`shared_preferences`), non nel profilo su Supabase: la biometria è del dispositivo, non dell'account. Tre valori: `true`, `false`, assente (= non ancora chiesto).
5. **"Esci" cancella la scelta:** chi entra dopo con un altro account sullo stesso telefono riceve di nuovo la domanda e non trova l'app bloccata con lo sblocco di prima.
6. **La domanda compare una volta per telefono** (e dopo ogni "Esci"), quando l'onboarding è completato e la scelta non c'è ancora. Chi aveva finito l'onboarding prima di questa fase la vede alla prossima apertura. Usa `SchermataOnboarding` **senza puntini** (`passo: null`): i puntini restano 4, uguali per web e telefono.
7. **Per attivare serve uno sblocco riuscito** (dalla domanda e dall'interruttore): così si è sicuri che funziona prima di bloccare l'app. Per disattivare basta l'interruttore (l'app è già sbloccata).
8. **Tolleranza di 30 secondi** (`tolleranzaBlocco`): al ritorno in primo piano l'app si blocca solo se è rimasta **in background** (stato `paused`) per almeno 30 secondi. Senza tolleranza, ogni foto scattata, ogni foto scelta dalla galleria e ogni PDF aperto nel visore (Fase 4) farebbero chiedere Face ID al ritorno. L'apertura a freddo chiede sempre.
9. **Contano solo `paused` e `resumed`:** lo stato `inactive` (centro di controllo, tendina delle notifiche, la richiesta di Face ID stessa) non blocca. Mentre una richiesta di sblocco è in corso, i cambi di stato si ignorano.
10. **Se il telefono non può più sbloccare** (codice e biometria tolti dalle impostazioni del telefono: `nonDisponibile`), l'app non resta chiusa per sempre: si apre senza chiedere, e la scelta salvata resta (torna a valere quando il telefono ha di nuovo un codice).
11. **Schermata bloccata:** l'app sotto resta montata (non si perdono moduli a metà), ma è nascosta, non si tocca e lo screen reader non la legge. La richiesta parte da sola; il pulsante "Sblocca" serve per riprovare.
12. **Prove:** in Chrome (dove la biometria non c'è) e sull'emulatore Android `Pixel_9` con l'impronta simulata. Niente APK, `.ipa` né release (spec §7.6): Face ID sull'iPhone si prova solo se lo sviluppatore lo chiede.

## Vincoli globali

- **Piattaforme (spec §7.1):** `local_auth` si configura per **iOS e Android in questa fase**:
  - iOS: `NSFaceIDUsageDescription` = "Usiamo Face ID per proteggere i dati di casa" in `ios/Runner/Info.plist` (target iOS già 15.0 ≥ 13.0);
  - Android: `<uses-permission android:name="android.permission.USE_BIOMETRIC"/>`, `MainActivity : FlutterFragmentActivity()`, `LaunchTheme` con parent `Theme.AppCompat.DayNight` (README di `local_auth_android`: evita crash su Android 8 e precedenti; il `minSdk` di Flutter è già 24).
- **Web:** `local_auth` non ha implementazione web. Sul web non si chiama **mai** `LocalAuthentication`: `main()` sceglie `BiometriaAssente` con `kIsWeb`.
- **Kit UI:** si importa `lib/ui/kit.dart`. Niente `Color(0x…)` fuori da `lib/ui/colori.dart` e `lib/ui/categorie.dart` (c'è un test); colori da `CasaColori.of(context)`, misure da `lib/ui/tokens.dart`. Nessun componente fatto "al volo" se il kit ne ha uno (`RigaImpostazione`, `SchermataOnboarding`, `SfondoCasa`, `MessaggioErrore`).
- **Testo fino a 1,5×** senza overflow: ogni schermata nuova ha un test con `scala: 1.5`. Aree da toccare ≥ 48×48.
- **Niente `Tooltip` nella schermata bloccata:** sta sopra il `Navigator`, dove non c'è un `Overlay`. Solo pulsanti con testo.
- **Git:** repo pubblica. Prima di ogni push `git log -1 --format=%ae` deve dare l'email noreply (non stampare altre email). I commit finiscono con `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`. Si committano solo i file di questa fase.
- **Testi dell'interfaccia** (`{nome}` = "Face ID" su iOS, "Impronta o viso" su Android):

  | Situazione | Testo |
  |---|---|
  | motivo nella richiesta del sistema (`localizedReason`) | "Sblocca Casa" |
  | titolo e annulla del dialogo Android / annulla iOS | "Sblocca Casa" / "Annulla" / "Annulla" |
  | schermata bloccata | titolo "Casa è bloccata", frase "Usa {nome} o il codice del telefono per entrare.", pulsante "Sblocca" |
  | troppi tentativi | "Troppi tentativi: riprova più tardi" |
  | qualsiasi altro errore dello sblocco | "Sblocco non riuscito, riprova" |
  | annullato dall'utente | nessun messaggio |
  | domanda dell'onboarding | titolo "Vuoi usare {nome}?", frase "Te lo chiediamo quando apri Casa o ci torni dopo un po'.", pulsanti "Sì" e "No" |
  | attivazione non riuscita (domanda e interruttore) | "{nome} non attivato" |
  | attivazione riuscita (interruttore) | messaggio breve "{nome} attivato" |
  | Impostazioni | sezione "Sicurezza", riga `RigaImpostazione(testo: {nome})` con lo `Switch` |

## Possibili problemi da controllare

1. **Il giro infinito:** la richiesta di Face ID rende l'app `inactive`, e su Android il codice del telefono apre un'altra schermata (l'app va in `paused` e torna). Nessuno dei due deve far partire un nuovo blocco. Test nel Task 3 (cambi di stato ignorati mentre `occupato`) e prova sull'emulatore nel Task 6.
2. **Foto, galleria e PDF della Fase 4:** dopo una foto scattata in 10 secondi l'app **non** si blocca; dopo 31 secondi in background sì. Test nel Task 3 (orologio finto) e prova nel Task 6.
3. **Schermate aperte sopra:** con le Impostazioni o un modulo aperti, il blocco copre anche quelli; sotto non si tocca niente e lo screen reader non legge niente; dopo lo sblocco si ritrova la schermata com'era, con il testo scritto. Test nel Task 4.
4. **Web:** nessun `MissingPluginException`, nessuna domanda, nessuna riga "Face ID" nelle Impostazioni, nessun blocco al ritorno sulla scheda del browser. Test nei Task 4 e 5, prova in Chrome nel Task 6.
5. **Telefono condiviso o cambiato:** dopo "Esci" la scelta è cancellata (il prossimo account riceve la domanda e non trova l'app bloccata); se il telefono non ha più codice né biometria, l'app si apre comunque. Test nei Task 3 e 5.

Anche il **doppio tocco** su "Sblocca", "Sì" o sull'interruttore deve fare **una sola** richiesta: il controller ignora le chiamate mentre è `occupato` (Task 3).

**Rischi accettati** (da riportare tra i "Deferred minors"):
- nell'elenco delle app recenti il telefono mostra l'ultima immagine di Casa anche se lo sblocco è attivo (servirebbe una schermata di privacy nativa);
- la scelta sta in `shared_preferences`, non in un archivio cifrato: chi ha già il telefono sbloccato e l'accesso ai file dell'app potrebbe togliere il blocco (lo sblocco protegge da chi prende in mano il telefono, non da chi lo smonta);
- Face ID sull'iPhone vero non si prova finché lo sviluppatore non chiede un `.ipa`; la compilazione iOS con `local_auth` si verifica solo allora.

---

### Task 0: Allineamento con il codice delle Fasi 3, 4 e 5

**File:**
- Modifica: questo piano.

- [ ] **Passo 1: punto di partenza** (solo dopo il via della sessione che ha avviato la Fase 6, a Fase 5 chiusa su `main`)
  - `git pull --ff-only`, poi `git status --porcelain` → vuoto (se ci sono modifiche non nostre, fermarsi e chiedere con `SendMessage`);
  - `flutter test` e `flutter analyze` → tutto verde;
  - `"/c/Program Files/GitHub CLI/gh.exe" run list --branch main -L 1` → l'ultima CI è verde.
- [ ] **Passo 2: leggere le Fasi 3, 4 e 5:** i loro piani in `docs/plans/` (compreso il "Registro dell'allineamento"), `lib/app.dart`, `lib/main.dart`, `lib/principale/`, `lib/impostazioni/`, `lib/onboarding/widgets.dart`, `test/fakes.dart`, `test/app_test.dart`, `test/impostazioni/`. Compilare la tabella:

  | Nome usato in questo piano (visto il 28/11) | Nome vero dopo la Fase 5 |
  |---|---|
  | `CasaApp({required bool supabaseConfigured, OnboardingController? controller, SpeseRepository? spese, DateTime Function() adesso})` (+ i repository aggiunti dalle Fasi 4 e 5) | |
  | `MaterialApp.builder: (context, child) => CorniceCasa(child: child!)` | |
  | `_schermata()`: passo `completato` → `SchermataPrincipale(key: ValueKey(casa.id), onboarding:, repository:, adesso:)` | |
  | `SchermataPrincipale` apre `ImpostazioniPage(controller: widget.onboarding)` con `Navigator.push` | |
  | `ImpostazioniPage({required OnboardingController controller})`: sezioni, ordine delle righe, `_esci()` con `popUntil(isFirst)` | |
  | `SchermataOnboarding({int? passo, required String titolo, String? frase, required Widget corpo})`, `totalePassi = 4` | |
  | `MessaggioErrore` (in `lib/onboarding/widgets.dart`) | |
  | `mostraNelKit(tester, figlio, {scala})` in `test/ui/aiuto.dart` | |
  | dove le Fasi 4 e 5 aprono fotocamera, galleria, scelta del PDF e visore del PDF | |
  | regola della versione in `pubspec.yaml` (es. `0.5.0` dopo la Fase 5 → `0.6.0`) | |

- [ ] **Passo 3: correggere il piano.** Sostituire i nomi con quelli veri e aggiornare i blocchi **Interfacce**. Se una fase precedente ha già aggiunto `shared_preferences` o una sezione "Sicurezza", togliere il passo doppio. Annotare ogni cambiamento nel **Registro dell'allineamento** in fondo al piano.
- [ ] **Passo 4: commit** `docs: piano della Fase 6 allineato al codice delle Fasi 3–5` e push.

---

### Task 1: `local_auth`, configurazione di iOS e Android e l'interfaccia `Biometria`

**File:**
- Modifica: `pubspec.yaml`, `ios/Runner/Info.plist`, `android/app/src/main/AndroidManifest.xml`, `android/app/src/main/kotlin/io/github/drahauts/casa/MainActivity.kt`, `android/app/src/main/res/values/styles.xml`, `android/app/src/main/res/values-night/styles.xml`
- Crea: `lib/sblocco/biometria.dart`, `lib/sblocco/local_auth_biometria.dart`
- Test: `test/sblocco/local_auth_biometria_test.dart`

**Interfacce:**
- Produce, in `lib/sblocco/biometria.dart`:
  - `enum EsitoBiometria { riuscito, annullato, nonDisponibile, troppiTentativi, errore }`
  - `abstract interface class Biometria { Future<bool> disponibile(); Future<EsitoBiometria> autentica(); }` (`autentica` non lancia mai: ogni errore diventa un esito)
  - `class BiometriaAssente implements Biometria`: `disponibile()` → `false`; `autentica()` → `nonDisponibile`
  - `String nomeSblocco(TargetPlatform piattaforma)`: `iOS` → `'Face ID'`, tutto il resto → `'Impronta o viso'`
- Produce, in `lib/sblocco/local_auth_biometria.dart`:
  - `class LocalAuthBiometria implements Biometria` con `LocalAuthBiometria({LocalAuthentication? auth})`
  - `disponibile()` = `auth.isDeviceSupported()` (vero anche con il solo codice); un'eccezione → `false`
  - `autentica()` chiama `auth.authenticate(localizedReason: 'Sblocca Casa', biometricOnly: false, sensitiveTransaction: false, persistAcrossBackgrounding: false, authMessages: const [AndroidAuthMessages(signInTitle: 'Sblocca Casa', cancelButton: 'Annulla'), IOSAuthMessages(cancelButton: 'Annulla')])`
  - `EsitoBiometria esitoDa(LocalAuthExceptionCode codice)` (funzione pubblica, per i test):

    | Codici `LocalAuthExceptionCode` | Esito |
    |---|---|
    | `userCanceled`, `systemCanceled`, `timeout`, `userRequestedFallback`, `authInProgress` | `annullato` |
    | `noCredentialsSet`, `noBiometricHardware`, `noBiometricsEnrolled` | `nonDisponibile` |
    | `temporaryLockout`, `biometricLockout` | `troppiTentativi` |
    | tutti gli altri (anche quelli futuri: l'enum può crescere) | `errore` |

  - `authenticate` che restituisce `false` → `annullato`; un'eccezione che non è `LocalAuthException` → `errore`.

- [ ] **Passo 1: pacchetti.** `flutter pub add local_auth:^3.0.2 shared_preferences:^2.5.6` e `flutter pub add --dev shared_preferences_platform_interface` (serve al Task 2). Leggere nella cache dei pacchetti i campi veri di `AndroidAuthMessages` e `IOSAuthMessages` (`local_auth_android`, `local_auth_darwin`): se i nomi differiscono da quelli sopra, correggere qui e nel Registro.
- [ ] **Passo 2: scrivere i test** con un `FakeLocalAuthentication implements LocalAuthentication` (risposte e numero di chiamate configurabili):
  - `esitoDa` per **ogni** valore di `LocalAuthExceptionCode.values` dà l'esito della tabella (ciclo sui valori: un valore nuovo cade in `errore`);
  - `authenticate` → `true` dà `riuscito`, `false` dà `annullato`; `LocalAuthException(code: temporaryLockout)` dà `troppiTentativi`; `StateError` dà `errore`;
  - `authenticate` riceve `localizedReason: 'Sblocca Casa'` e `biometricOnly: false`;
  - `disponibile()`: `isDeviceSupported` vero → `true`, che lancia → `false`;
  - `BiometriaAssente`: `false` e `nonDisponibile`; `nomeSblocco(TargetPlatform.iOS)` → `'Face ID'`, `TargetPlatform.android` → `'Impronta o viso'`.
- [ ] **Passo 3:** `flutter test test/sblocco/local_auth_biometria_test.dart` → FAIL (file mancanti).
- [ ] **Passo 4: implementare** i due file.
- [ ] **Passo 5: configurare le piattaforme** (spec §7.1, stessa fase):
  - `Info.plist`: `<key>NSFaceIDUsageDescription</key><string>Usiamo Face ID per proteggere i dati di casa</string>`;
  - `AndroidManifest.xml`: `USE_BIOMETRIC` sotto `INTERNET`, con un commento in italiano;
  - `MainActivity.kt`: `import io.flutter.embedding.android.FlutterFragmentActivity` e `class MainActivity : FlutterFragmentActivity()`;
  - `values/styles.xml` e `values-night/styles.xml`: `LaunchTheme` con `parent="Theme.AppCompat.DayNight"` (lasciando `windowBackground`). Se la compilazione Android del Task 6 non trova `Theme.AppCompat`, aggiungere `androidx.appcompat:appcompat` (versione stabile più recente) in `android/app/build.gradle.kts`.
- [ ] **Passo 6:** test verdi, `flutter analyze` pulito.
- [ ] **Passo 7: commit** `feat: local_auth configurato per iOS e Android dietro l'interfaccia Biometria` e push.

---

### Task 2: Dove si salva la scelta

**File:**
- Crea: `lib/sblocco/preferenze_sblocco.dart`
- Modifica: `test/fakes.dart`
- Test: `test/sblocco/preferenze_sblocco_test.dart`

**Interfacce:**
- Produce:
  - `abstract interface class PreferenzeSblocco { Future<bool?> leggi(); Future<void> salva(bool attivo); Future<void> dimentica(); }`
  - `class SharedPreferencesSblocco implements PreferenzeSblocco` con `SharedPreferencesSblocco({SharedPreferencesAsync? preferenze})` e `static const chiave = 'sblocco_biometrico'`; `dimentica()` = `remove(chiave)`.
  - In `test/fakes.dart`: `FakePreferenzeSblocco implements PreferenzeSblocco` (`bool? valore`, `int salvataggi`, `bool errore` che fa lanciare `leggi`); `FakeBiometria implements Biometria` (`bool disponibileValore = true`, `List<EsitoBiometria> esiti` restituiti in ordine, `int richieste`, e un `Completer<EsitoBiometria>? sospesa` per tenere una richiesta "in corso" nei test del doppio tocco).

- [ ] **Passo 1: scrivere il test** con `SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty()` (da `shared_preferences_platform_interface`; se i nomi sono cambiati, cercarli nei test del pacchetto nella cache e annotarlo nel Registro):
  - all'inizio `leggi()` → `null`;
  - `salva(true)` → `leggi()` dà `true`; `salva(false)` → `false`;
  - `dimentica()` → di nuovo `null`.
- [ ] **Passo 2:** FAIL. **Passo 3:** implementare `SharedPreferencesSblocco` e i due fake. **Passo 4:** verdi + analyze.
- [ ] **Passo 5: commit** `feat: la scelta dello sblocco salvata sul telefono` e push.

---

### Task 3: `SbloccoController` (TDD con i fake)

**File:**
- Crea: `lib/sblocco/sblocco_controller.dart`
- Test: `test/sblocco/sblocco_controller_test.dart`

**Interfacce:**
- Consuma: `Biometria`, `EsitoBiometria`, `nomeSblocco` (Task 1); `PreferenzeSblocco` e i fake (Task 2).
- Produce:
  - `enum StatoSblocco { caricamento, libero, bloccato }`
  - `const tolleranzaBlocco = Duration(seconds: 30);`
  - `class SbloccoController extends ChangeNotifier`, costruttore `SbloccoController({required Biometria biometria, required PreferenzeSblocco preferenze, DateTime Function() adesso = DateTime.now, TargetPlatform? piattaforma})` (`piattaforma` null → `defaultTargetPlatform`)
  - lettura: `StatoSblocco stato`, `bool disponibile`, `bool? attivo` (null = mai chiesto), `bool get daChiedere` (= `stato != caricamento && disponibile && attivo == null`), `bool occupato`, `String? errore`, `String get nome` (= `nomeSblocco(piattaforma)`)
  - `Future<void> avvia()`: legge `disponibile()` e `leggi()`; se `attivo == true && disponibile` → `bloccato` e chiama `sblocca()`; altrimenti `libero`. Se `leggi()` lancia: `attivo = null`, `libero`.
  - `Future<void> sblocca()`: ignorata se `occupato`. Esiti: `riuscito` → `libero`, `errore = null`; `annullato` → resta `bloccato`, `errore = null`; `nonDisponibile` → `libero` (decisione 10); `troppiTentativi` → "Troppi tentativi: riprova più tardi"; `errore` → "Sblocco non riuscito, riprova".
  - `Future<bool> attiva()`: ignorata (→ `false`) se `occupato`; chiede `autentica()`; solo con `riuscito` salva `true` e restituisce `true`; altrimenti `errore = '$nome non attivato'` e `false`.
  - `Future<void> disattiva()`: salva `false`, senza chiedere lo sblocco.
  - `Future<void> rispondi({required bool si})`: `si` → `attiva()`; `no` → `disattiva()`.
  - `Future<void> dimentica()`: `preferenze.dimentica()`, `attivo = null`, `libero`.
  - `void inBackground()`: ignorata se `occupato`; ricorda `adesso()`.
  - `void inPrimoPiano()`: ignorata se `occupato`. Se `stato == bloccato` → richiama `sblocca()` (la richiesta di prima era stata annullata dal sistema). Altrimenti, se `attivo == true && disponibile` e c'è un'ora di `inBackground` di almeno `tolleranzaBlocco` fa → `bloccato` e `sblocca()`. In ogni caso dimentica l'ora.

- [ ] **Passo 1: scrivere i test** (orologio finto con un `DateTime` che il test fa avanzare):
  1. `avvia()` con scelta `true` e biometria riuscita → passa per `bloccato`, poi `libero`; `richieste == 1`.
  2. `avvia()` con scelta `true` ed esito `annullato` → `bloccato`, `errore == null`; `sblocca()` con `riuscito` → `libero`.
  3. `avvia()` con scelta `false` o `null` → `libero`, `richieste == 0`; con `null` e disponibile → `daChiedere == true`.
  4. `BiometriaAssente` (web) con scelta `true` → `libero`, `daChiedere == false`, `richieste == 0`.
  5. Scelta `true` ma esito `nonDisponibile` → `libero`; la scelta salvata resta `true`.
  6. `troppiTentativi` → `errore == 'Troppi tentativi: riprova più tardi'`; `errore` → `'Sblocco non riuscito, riprova'`; entrambi `bloccato`.
  7. **Tolleranza:** libero e attivo → `inBackground()`, +10 s, `inPrimoPiano()` → resta `libero`, `richieste` invariato; `inBackground()`, +31 s, `inPrimoPiano()` → `bloccato` e una richiesta in più.
  8. **Giro infinito:** con una richiesta sospesa (`Completer`), `inBackground()` e `inPrimoPiano()` dopo 60 s non fanno niente; completata con `riuscito` → `libero`, `richieste == 1`.
  9. `bloccato` dopo un `annullato`, poi `inPrimoPiano()` → nuova richiesta anche senza tolleranza.
  10. **Doppio tocco:** due `sblocca()` di fila con la prima sospesa → `richieste == 1`; lo stesso per due `attiva()`.
  11. `attiva()` con `riuscito` → `true`, `attivo == true`, `salvataggi == 1`; con `annullato` → `false`, niente salvato, `errore == 'Face ID non attivato'` (piattaforma iOS).
  12. `disattiva()` → `attivo == false`, `richieste == 0`; `rispondi(si: false)` uguale.
  13. `dimentica()` → `attivo == null`, `libero`; la preferenza finta è `null`.
  14. Con scelta `false`, +60 s in background → resta `libero`.
  15. Ogni cambio di stato chiama i listener (`notifyListeners`).
- [ ] **Passo 2:** FAIL. **Passo 3:** implementare. **Passo 4:** verdi + analyze.
- [ ] **Passo 5: commit** `feat: SbloccoController con blocco all'apertura e al ritorno in primo piano` e push.

---

### Task 4: La schermata bloccata sopra tutta l'app

**File:**
- Crea: `lib/sblocco/cancello_sblocco.dart`
- Modifica: `lib/app.dart`, `lib/main.dart`
- Test: `test/sblocco/cancello_sblocco_test.dart`, `test/app_test.dart`

**Interfacce:**
- Consuma: `SbloccoController` (Task 3), `LocalAuthBiometria`/`BiometriaAssente` (Task 1), `SharedPreferencesSblocco` (Task 2).
- Produce:
  - `class CancelloSblocco extends StatefulWidget` con `CancelloSblocco({required SbloccoController controller, required Widget child})`. Nello stato: un `AppLifecycleListener(onPause: controller.inBackground, onResume: controller.inPrimoPiano)`, tolto in `dispose`. Disegna uno `Stack`:
    - sotto, sempre montato: `child` dentro `ExcludeSemantics(excluding: !libero)`, `IgnorePointer(ignoring: !libero)`, `ExcludeFocus(excluding: !libero)`, `TickerMode(enabled: libero)` e `Offstage(offstage: !libero)` (nascosto, ma con lo stato conservato);
    - sopra: con `caricamento` solo `SfondoCasa` (niente contenuto che lampeggia); con `bloccato` la `SchermataBloccata`.
  - `class SchermataBloccata extends StatelessWidget` con `SchermataBloccata({required SbloccoController controller})`: `Scaffold` trasparente, `SfondoCasa`, `SafeArea`, al centro (scorrevole) l'icona `lock_rounded` grande in `testoSecondario`, titolo "Casa è bloccata" (`headlineSmall`, `Semantics(header: true)`), frase "Usa {nome} o il codice del telefono per entrare." (`bodySmall`), `MessaggioErrore(controller.errore)` e `FilledButton.icon` "Sblocca" (icona `face_rounded` su iOS, `fingerprint_rounded` altrove), disabilitato mentre `occupato`. **Niente `Tooltip`** (non c'è `Overlay`).
  - `CasaApp` riceve `SbloccoController? sblocco`; `builder: (context, child) => CorniceCasa(child: sblocco == null ? child! : CancelloSblocco(controller: sblocco, child: child!))`. Con `null` (test vecchi, Supabase non configurato) tutto resta com'è.
  - `main()`: `final sblocco = SbloccoController(biometria: kIsWeb ? BiometriaAssente() : LocalAuthBiometria(), preferenze: SharedPreferencesSblocco());`, `sblocco.avvia()` senza `await` (come `controller.avvia()`), passato a `CasaApp`, solo se Supabase è configurato.

- [ ] **Passo 1: scrivere i test** (con `FakeBiometria`, `FakePreferenzeSblocco` e lo stesso orologio finto del Task 3; il ciclo di vita con `tester.binding.handleAppLifecycleStateChanged(...)` passando per `inactive` → `hidden` → `paused` e ritorno):
  - scelta `true`, esito `annullato` → si vedono "Casa è bloccata" e "Sblocca"; il contenuto sotto (un `Text('Segreto')` di prova) non si trova con `find.text` normale né con lo screen reader (`tester.getSemantics`/`find.bySemanticsLabel`), e un tocco su quella posizione non arriva al pulsante sotto;
  - tocco su "Sblocca" con esito `riuscito` → "Segreto" visibile;
  - **schermate sopra:** si apre con `Navigator.push` una pagina con un `TextField`, si scrive "ciao"; in background per 31 s e ritorno → schermata bloccata sopra la pagina; sblocco → la pagina c'è ancora con "ciao";
  - in background per 10 s e ritorno → nessun blocco;
  - `troppiTentativi` → si vede "Troppi tentativi: riprova più tardi";
  - con una richiesta sospesa il pulsante "Sblocca" è disabilitato;
  - con `scala: 1.5` nessun overflow (anche su uno schermo basso, 360×640);
  - `app_test.dart`: `CasaApp` con `BiometriaAssente` (web) e scelta `true` → nessuna schermata bloccata, l'onboarding si vede come prima; i test esistenti senza `sblocco` restano verdi senza modifiche.
- [ ] **Passo 2:** FAIL. **Passo 3:** implementare. **Passo 4:** verdi + analyze.
- [ ] **Passo 5: commit** `feat: schermata bloccata sopra tutta l'app, all'apertura e al ritorno` e push.

---

### Task 5: "Vuoi usare Face ID?", l'interruttore nelle Impostazioni e "Esci"

**File:**
- Crea: `lib/sblocco/domanda_sblocco.dart`
- Modifica: `lib/app.dart`, `lib/principale/schermata_principale.dart`, `lib/impostazioni/impostazioni_page.dart`
- Test: `test/sblocco/domanda_sblocco_test.dart`, `test/impostazioni/impostazioni_page_test.dart`, `test/app_test.dart`

**Interfacce:**
- Consuma: `SbloccoController` (Task 3), `CasaApp(sblocco:)` (Task 4).
- Produce:
  - `class DomandaSblocco extends StatelessWidget` con `DomandaSblocco({required SbloccoController controller})`: `SchermataOnboarding(passo: null, titolo: 'Vuoi usare ${controller.nome}?', frase: "Te lo chiediamo quando apri Casa o ci torni dopo un po'.", corpo: …)`; nel corpo `MessaggioErrore(controller.errore)`, `FilledButton` "Sì" → `rispondi(si: true)` e `OutlinedButton` "No" → `rispondi(si: false)`, entrambi disabilitati mentre `occupato`.
  - `CasaApp._schermata`, passo `completato`: se `sblocco?.daChiedere == true` → `DomandaSblocco`, altrimenti `SchermataPrincipale` come prima. Il `ListenableBuilder` ascolta `Listenable.merge([controller, if (sblocco != null) sblocco])`.
  - `SchermataPrincipale` riceve `SbloccoController? sblocco` e lo passa a `ImpostazioniPage`.
  - `ImpostazioniPage` riceve `SbloccoController? sblocco`:
    - se `sblocco != null && sblocco.disponibile`: dopo la sezione della casa, `IntestazioneSezione(titolo: 'Sicurezza')` e `RigaImpostazione(icona: face_rounded su iOS / fingerprint_rounded altrove, testo: sblocco.nome, finale: Switch(value: sblocco.attivo == true, onChanged: sblocco.occupato ? null : …))`. Acceso → `attiva()`: `true` → messaggio breve "{nome} attivato"; `false` → messaggio breve "{nome} non attivato" e lo `Switch` resta spento. Spento → `disattiva()`;
    - altrimenti (web) niente sezione "Sicurezza";
    - `_esci()`: dopo `controller.esci()` riuscito (passo `benvenuto`) → `await sblocco?.dimentica()`, poi `popUntil(isFirst)` come prima.
  - L'`Switch` prende il colore `primario` dal tema del kit (spec del kit §8.5): non si colora a mano.

- [ ] **Passo 1: scrivere i test:**
  - `DomandaSblocco`: "Sì" con esito `riuscito` → `attivo == true`; con `annullato` → si vede "Face ID non attivato" e la domanda resta; "No" → `attivo == false`, `richieste == 0`; doppio tocco su "Sì" con richiesta sospesa → una richiesta; `scala: 1.5` senza overflow.
  - `app_test.dart`: onboarding completato + biometria disponibile + scelta `null` → "Vuoi usare Face ID?"; dopo "No" → la Dashboard ("Bentornato,"); con scelta già `false` → subito la Dashboard; con `BiometriaAssente` → mai la domanda.
  - **Telefono condiviso:** scelta `true`, Impostazioni → "Esci" → benvenuto, la preferenza finta è `null`, nessuna schermata bloccata; accesso con un altro account → la domanda di nuovo.
  - `impostazioni_page_test.dart`: con biometria disponibile si vedono "Sicurezza" e la riga "Face ID" con lo `Switch` spento; tocco con esito `riuscito` → `Switch` acceso e messaggio "Face ID attivato"; con `annullato` → resta spento e "Face ID non attivato"; tocco su acceso → spento senza richieste; con `BiometriaAssente` nessuna riga "Face ID" né "Sicurezza"; con `TargetPlatform.android` la riga dice "Impronta o viso"; `scala: 1.5` senza overflow.
- [ ] **Passo 2:** FAIL. **Passo 3:** implementare. **Passo 4:** verdi + analyze.
- [ ] **Passo 5: commit** `feat: domanda Face ID nell'onboarding e interruttore nelle Impostazioni` e push.

---

### Task 6: Prova completa e chiusura

**File:** nessuno nuovo (solo correzioni se la prova trova problemi, ognuna con il suo test).

- [ ] **Passo 1:** `flutter test` e `flutter analyze` → verdi.
- [ ] **Passo 2: prova in Chrome** con il browser integrato (configurazione `app` di `.claude/launch.json`, oppure `flutter run -d web-server --web-port 8080 --dart-define-from-file=env/dev.json` in background). 👤 Se serve accedere, la password la scrive solo lo sviluppatore. Controlli:
  1. nessun errore nella console (`read_console_messages`), in particolare nessun `MissingPluginException`;
  2. dopo l'accesso nessuna domanda "Vuoi usare…?"; nelle Impostazioni nessuna sezione "Sicurezza";
  3. un'altra scheda del browser per più di 30 secondi e ritorno → nessun blocco; ricaricando la pagina la sessione resta (spec §7.2).
- [ ] **Passo 3: biometria sull'emulatore Android `Pixel_9`** (adb in `%LOCALAPPDATA%\Android\sdk\platform-tools\adb.exe`; `adb -e shell input keyevent KEYCODE_WAKEUP` se lo schermo è nero; screenshot catturati con Bash, `adb -e exec-out screencap -p > <scratchpad>/x.png`):
  1. nelle impostazioni dell'emulatore registrare un PIN e un'impronta (durante la registrazione `adb -e emu finger touch 1` più volte);
  2. `flutter run -d <emulatore> --dart-define-from-file=env/dev.json` in background (esecuzione di sviluppo, non una build da distribuire). La compilazione dimostra la configurazione Android (`FlutterFragmentActivity`, tema AppCompat, permesso);
  3. domanda "Vuoi usare Impronta o viso?" → "Sì" → dialogo "Sblocca Casa" → `adb -e emu finger touch 1` → Dashboard;
  4. tasto Home, attesa di 35 secondi, ritorno all'app → schermata bloccata con la richiesta → impronta → l'app riappare dov'era;
  5. con le Impostazioni aperte, stesso giro → la schermata bloccata copre le Impostazioni;
  6. ritorno dopo 10 secondi → nessun blocco; fotocamera della Fase 4 (foto scattata subito) → nessun blocco al ritorno;
  7. dialogo di sblocco → "Usa PIN" → il PIN → si entra e **non** riparte un'altra richiesta (Possibili problemi 1);
  8. `adb -e emu finger touch 2` (impronta non registrata) più volte → il sistema mostra l'errore e poi offre il PIN; nessun crash;
  9. app chiusa del tutto e riaperta → richiesta all'apertura;
  10. Impostazioni → interruttore spento → ritorno dopo 35 s → nessun blocco; "Esci" → nuovo accesso → di nuovo la domanda.
- [ ] **Passo 4: Face ID sull'iPhone:** solo se lo sviluppatore lo chiede. In quel caso: preparare il tag/la corsa di `ios.yml` e chiederlo con `SendMessage` alla sessione che ha avviato la Fase 6 (👤 il sideloading lo fa lo sviluppatore), poi provare apertura, ritorno dopo 35 s, Face ID fallito → codice del telefono.
- [ ] **Passo 5:** versione in `pubspec.yaml` secondo la regola delle fasi precedenti (Task 0); niente APK, `.ipa` né release. Commit `chore: versione 0.6.0` (se la regola lo prevede) e push.
- [ ] **Passo 6:** CI su `main` verde (`"/c/Program Files/GitHub CLI/gh.exe" run watch`); cartella `.superpowers/sdd/<piano>/` rimossa se c'è; processi `flutter run` fermati.

---

### Revisione finale

- [ ] Un subagente revisore su modello **opus** controlla tutto il lavoro della fase (`git diff <commit prima del Task 1>..HEAD`) contro le due spec e questo piano, con attenzione ai "Possibili problemi".
- [ ] I problemi **Critical** e **Important** si correggono in TDD (prima il test che li mostra), con commit e push; poi test, analyze e CI di nuovo verdi.
- [ ] Messaggio finale alla sessione che ha avviato la Fase 6, con **"Rulings I made"** (le decisioni sopra, più quelle prese durante il lavoro) e **"Deferred minors"** (i rischi accettati e i punti minori della revisione).

---

**Fine della Fase 6:** sull'app per telefono Casa si apre con Face ID o con l'impronta (e con il codice del telefono se non riesce), all'apertura e al ritorno dopo un po'; si attiva o si spegne dalla domanda finale dell'onboarding o dalle Impostazioni; sul web non cambia niente. La prossima è la **Fase 7 "Casa condivisa"** (la ragazza entra con il codice dal web, dove lo sblocco non c'è).

## Registro dell'allineamento

*(Lo compila il Task 0: ogni nome o interfaccia cambiati rispetto a quelli visti il 28/11, e i passi tolti perché già fatti dalle Fasi 3–5. Lo aggiornano anche i Task 1 e 2 se i nomi di `local_auth` o di `shared_preferences_platform_interface` sono diversi.)*
