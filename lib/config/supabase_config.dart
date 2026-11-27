/// Configurazione di Supabase, passata da fuori con
/// `--dart-define-from-file=env/dev.json`.
///
/// Se i valori mancano (per esempio nei test o nella CI), l'app funziona lo
/// stesso, ma senza collegarsi a Supabase.
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
