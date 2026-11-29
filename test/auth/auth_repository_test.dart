import 'dart:convert';

import 'package:casa/auth/auth_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('il link email è accettato solo sulla destinazione prevista', () {
    expect(
      SupabaseAuthRepository.callbackSdkConsentito(
        Uri.parse('io.github.drahauts.casa://auth/email?code=esempio'),
      ),
      isTrue,
    );
    expect(
      SupabaseAuthRepository.callbackSdkConsentito(
        Uri.parse('io.github.drahauts.casa.oauth://auth/callback?code=esempio'),
      ),
      isFalse,
    );
    expect(
      SupabaseAuthRepository.callbackSdkConsentito(
        Uri.parse('io.github.drahauts.casa://auth/email'),
      ),
      isFalse,
    );
  });

  test('la richiesta di recupero usa PKCE e il link email dell’app', () async {
    SharedPreferences.setMockInitialValues({});
    final preferenze = await SharedPreferences.getInstance();
    final richieste = <http.Request>[];
    final client = SupabaseClient(
      'https://casa.example.com',
      'publishable-key-di-test',
      authOptions: AuthClientOptions(
        authFlowType: AuthFlowType.pkce,
        autoRefreshToken: false,
        pkceAsyncStorage: SharedPreferencesGotrueAsyncStorage(),
      ),
      httpClient: MockClient((richiesta) async {
        richieste.add(richiesta);
        return http.Response(
          '{}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );
    addTearDown(client.dispose);

    final repository = SupabaseAuthRepository(client, preferenze);
    await repository.inviaLinkRecupero(' danila@example.com ');
    final richiesta = richieste.single;
    final corpo = jsonDecode(richiesta.body) as Map<String, dynamic>;
    expect(richiesta.method, 'POST');
    expect(richiesta.url.path, '/auth/v1/recover');
    expect(
      richiesta.url.queryParameters['redirect_to'],
      'io.github.drahauts.casa://auth/email',
    );
    expect(corpo['email'], 'danila@example.com');
    expect(corpo['code_challenge_method'], 's256');
    expect(corpo['code_challenge'], isNotEmpty);
    expect(repository.currentUserId, isNull);
  });
}
