# Casa

Un assistente digitale per la vita di casa, scritto in **Flutter**: spese (affitto, condominio, bollette), cose da fare e uno storico consultabile con ricevute e fatture. Funziona su iPhone, Android e web, con i dati su **Supabase**.

È anche un progetto di studio: lo sto costruendo per imparare lo sviluppo mobile.

- Documento di progetto: [docs/specs/2026-11-27-assistente-casa-design.md](docs/specs/2026-11-27-assistente-casa-design.md)
- Piani di lavoro: [docs/plans/](docs/plans/)

## Avviare l'app

1. Copia `env/dev.example.json` in `env/dev.json` e inserisci l'URL e la chiave *publishable* del tuo progetto Supabase. Il file `env/dev.json` non viene mai salvato su git.
2. Avvia l'app in Chrome:

   ```bash
   flutter run -d chrome --dart-define-from-file=env/dev.json
   ```

## Catalogo dei componenti (solo debug)

Il kit UI (`lib/ui/`) ha un catalogo che mostra ogni componente, con il tema scuro o chiaro e il testo a 1×, 1,3× o 1,5×:

```bash
flutter run -d chrome -t lib/main_catalogo.dart
```

Il catalogo non serve Supabase e non entra nell'app: in release mostra una pagina vuota.

## Android (APK)

```powershell
.\tool\build_apk.ps1
```

Lo script controlla `env/dev.json` e lancia `flutter build apk --release --dart-define-from-file=env/dev.json`. Non usare `flutter build apk` da solo: senza `--dart-define-from-file` l'app mostra "Supabase non configurato".

Il file si trova in `build/app/outputs/flutter-apk/app-release.apk`. Si installa mandando il file al telefono, dopo aver permesso l'installazione da "origini sconosciute".

> ⚠️ L'APK è firmato con la chiave di debug di questo PC, cioè il file `%USERPROFILE%\.android\debug.keystore`. Gli aggiornamenti vanno firmati **con lo stesso file**: con un'altra chiave Android rifiuta l'aggiornamento, e bisogna disinstallare e reinstallare l'app. **Fai un backup di quel file** (per esempio su una chiavetta): se cambi PC, copialo nella stessa cartella. Una chiave di rilascio vera servirà quando l'app andrà sul Play Store.

## iPhone (.ipa)

L'`.ipa` lo crea GitHub Actions su un Mac nel cloud, senza firma.

1. Avvia la build: scheda **Actions → iOS → Run workflow**, oppure

   ```bash
   gh workflow run ios.yml
   ```

2. Quando è verde, scarica il file:

   ```bash
   gh run download -n casa-ipa
   ```

3. Installalo sull'iPhone con [Sideloadly](https://sideloadly.io) e un Apple ID. La prima volta, sull'iPhone attiva **Modalità sviluppatore** e autorizza lo sviluppatore in *Impostazioni → Generali → VPN e gestione dispositivi*.

Con un Apple ID gratuito l'app **scade dopo 7 giorni**: per rinnovarla ripeti il punto 3, senza perdere i dati. Ogni tag `vX.Y.Z` allega l'`.ipa` alla release in automatico.

## Test

```bash
flutter test
flutter analyze
```
