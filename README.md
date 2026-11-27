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

## Android (APK)

```bash
flutter build apk --release --dart-define-from-file=env/dev.json
```

Il file si trova in `build/app/outputs/flutter-apk/app-release.apk`. Si installa mandando il file al telefono, dopo aver permesso l'installazione da "origini sconosciute".

> ⚠️ L'APK è firmato con la chiave di debug **di questo PC**. Gli aggiornamenti vanno compilati **sempre dallo stesso PC**: con un'altra chiave Android rifiuta l'aggiornamento, e bisogna disinstallare e reinstallare l'app. Una chiave di rilascio vera servirà quando l'app andrà sul Play Store.

## Test

```bash
flutter test
flutter analyze
```
