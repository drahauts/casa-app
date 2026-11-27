import 'package:casa/config/supabase_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('senza dart-define Supabase risulta non configurato', () {
    expect(SupabaseConfig.isConfigured, isFalse);
  });
}
