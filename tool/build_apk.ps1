# Costruisce l'APK di release passando SEMPRE la configurazione Supabase.
#
# Perché esiste: `SupabaseConfig` legge URL e chiave con
# `String.fromEnvironment`, cioè valori "cuciti" dentro l'app al momento
# della build. Se lanci `flutter build apk` senza
# `--dart-define-from-file=env/dev.json`, l'APK nasce senza valori e
# mostra "Supabase non configurato".
#
# Uso (dalla cartella del progetto):  .\tool\build_apk.ps1

$ErrorActionPreference = 'Stop'
$envFile = Join-Path $PSScriptRoot '..\env\dev.json'

if (-not (Test-Path $envFile)) {
    Write-Error "Manca env/dev.json: copia env/dev.example.json e inserisci URL e chiave Supabase."
}

$config = Get-Content $envFile -Raw | ConvertFrom-Json
if (-not $config.SUPABASE_URL -or -not $config.SUPABASE_PUBLISHABLE_KEY) {
    Write-Error "env/dev.json deve contenere SUPABASE_URL e SUPABASE_PUBLISHABLE_KEY."
}
if (-not $config.SUPABASE_PUBLISHABLE_KEY.StartsWith('sb_publishable_')) {
    Write-Error "SUPABASE_PUBLISHABLE_KEY deve iniziare con sb_publishable_ (mai una chiave segreta)."
}

flutter build apk --release --dart-define-from-file=env/dev.json
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

Write-Host "APK pronto: build\app\outputs\flutter-apk\app-release.apk"
