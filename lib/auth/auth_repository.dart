import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_exception.dart';
import '../core/preferenze.dart';
import '../core/supabase_client.dart';
import '../core/supabase_errors.dart';

part 'auth_repository.g.dart';

enum ProviderSocial { apple, google }

enum EventoAuth { accesso, uscita, recupero }

enum EsitoSocial { autenticato, annullato, trasferitoAlBrowser }

/// Registrazione, accesso e uscita.
abstract interface class AuthRepository {
  /// L'id dell'utente che ha fatto l'accesso, o null.
  String? get currentUserId;
  Stream<EventoAuth> get eventi;
  bool get recuperoInCorso;

  Future<void> signUp({required String email, required String password});
  Future<void> signIn({required String email, required String password});
  Future<EsitoSocial> signInSocial(ProviderSocial provider);
  Future<void> inviaLinkRecupero(String email);
  Future<void> aggiornaPassword(String password);
  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client, this._preferenze);

  final SupabaseClient _client;
  final SharedPreferences _preferenze;
  static const _chiaveRecupero = 'casa.auth.utenteInRecupero';
  static const _schemaOAuth = 'io.github.drahauts.casa.oauth';
  static final _callbackOAuth = Uri.parse('$_schemaOAuth://auth/callback');
  static final _callbackEmail = Uri.parse(
    'io.github.drahauts.casa://auth/email',
  );

  static Uri get _callbackWeb {
    final base = Uri.base;
    return Uri(
      scheme: base.scheme,
      host: base.host,
      port: base.hasPort ? base.port : null,
      path: base.path,
    );
  }

  static bool _stessaDestinazione(Uri uri, Uri destinazione) =>
      uri.scheme == destinazione.scheme &&
      uri.authority == destinazione.authority &&
      uri.path == destinazione.path;

  /// I callback email arrivano al client Supabase. Il browser mobile ha
  /// un canale separato, gestito da FlutterWebAuth2.
  static bool callbackSdkConsentito(Uri uri) {
    final destinazione = kIsWeb ? _callbackWeb : _callbackEmail;
    final parametri = _parametriCallback(uri);
    return _stessaDestinazione(uri, destinazione) &&
        [
          'code',
          'error',
          'error_code',
          'error_description',
        ].any(parametri.containsKey) &&
        !parametri.containsKey('access_token');
  }

  static Map<String, String> _parametriCallback(Uri uri) {
    final frammento = Uri.tryParse('?${uri.fragment}');
    return {...?frammento?.queryParameters, ...uri.queryParameters};
  }

  String get _redirectEmail =>
      (kIsWeb ? _callbackWeb : _callbackEmail).toString();

  @override
  String? get currentUserId => _client.auth.currentSession?.user.id;

  @override
  bool get recuperoInCorso =>
      currentUserId != null &&
      _preferenze.getString(_chiaveRecupero) == currentUserId;

  @override
  Stream<EventoAuth> get eventi => _client.auth.onAuthStateChange
      .asyncExpand((stato) async* {
        switch (stato.event) {
          case AuthChangeEvent.passwordRecovery:
            final id = stato.session?.user.id;
            if (id == null || id != currentUserId) return;
            await _preferenze.setString(_chiaveRecupero, id);
            yield EventoAuth.recupero;
          case AuthChangeEvent.signedIn:
            yield EventoAuth.accesso;
          case AuthChangeEvent.signedOut:
            await _preferenze.remove(_chiaveRecupero);
            yield EventoAuth.uscita;
          default:
            break;
        }
      })
      .handleError((Object errore) {
        if (errore is AuthException &&
            (errore.code == 'access_denied' ||
                errore.statusCode == 'access_denied')) {
          return;
        }
        if (errore is AuthRetryableFetchException) {
          throw AppException.nessunaConnessione;
        }
        throw const AppException(
          'Il link di accesso o recupero non è valido. Riprova.',
        );
      });

  @override
  Future<void> signUp({required String email, required String password}) {
    return traduciErrori(
      () => _client.auth.signUp(
        email: email.trim(),
        password: password,
        emailRedirectTo: _redirectEmail,
      ),
    );
  }

  @override
  Future<EsitoSocial> signInSocial(ProviderSocial provider) async {
    try {
      return await traduciErrori(() async {
        if (!kIsWeb &&
            defaultTargetPlatform == TargetPlatform.iOS &&
            provider == ProviderSocial.apple) {
          final nonce = _client.auth.generateRawNonce();
          final credenziale = await SignInWithApple.getAppleIDCredential(
            scopes: const [AppleIDAuthorizationScopes.email],
            nonce: sha256.convert(utf8.encode(nonce)).toString(),
          );
          final token = credenziale.identityToken;
          if (token == null) throw AppException.generico;
          await _client.auth.signInWithIdToken(
            provider: OAuthProvider.apple,
            idToken: token,
            nonce: nonce,
          );
          return EsitoSocial.autenticato;
        }

        final oauth = switch (provider) {
          ProviderSocial.apple => OAuthProvider.apple,
          ProviderSocial.google => OAuthProvider.google,
        };
        if (kIsWeb) {
          final aperto = await _client.auth.signInWithOAuth(
            oauth,
            redirectTo: _callbackWeb.toString(),
          );
          if (!aperto) throw AppException.generico;
          return EsitoSocial.trasferitoAlBrowser;
        }

        final richiesta = await _client.auth.getOAuthSignInUrl(
          provider: oauth,
          redirectTo: _callbackOAuth.toString(),
        );
        final risposta = Uri.parse(
          await FlutterWebAuth2.authenticate(
            url: richiesta.url,
            callbackUrlScheme: _schemaOAuth,
          ),
        );
        if (!_stessaDestinazione(risposta, _callbackOAuth)) {
          throw AppException.generico;
        }
        final parametri = _parametriCallback(risposta);
        if (parametri['error'] == 'access_denied' ||
            parametri['error_code'] == 'access_denied') {
          return EsitoSocial.annullato;
        }
        final codice = risposta.queryParameters['code'];
        if (codice == null ||
            codice.isEmpty ||
            parametri.containsKey('access_token')) {
          throw const AppException(
            'Il provider non ha completato l’accesso. Riprova.',
          );
        }
        await _client.auth.exchangeCodeForSession(codice);
        return EsitoSocial.autenticato;
      });
    } on SignInWithAppleAuthorizationException catch (errore) {
      if (errore.code == AuthorizationErrorCode.canceled) {
        return EsitoSocial.annullato;
      }
      throw const AppException('Accesso con Apple non riuscito. Riprova.');
    } on PlatformException catch (errore) {
      if (errore.code == 'CANCELED') return EsitoSocial.annullato;
      throw const AppException(
        'Impossibile completare l’accesso nel browser. Riprova.',
      );
    }
  }

  @override
  Future<void> inviaLinkRecupero(String email) => traduciErrori(
    () => _client.auth.resetPasswordForEmail(
      email.trim(),
      redirectTo: _redirectEmail,
    ),
  );

  @override
  Future<void> aggiornaPassword(String password) async {
    if (!recuperoInCorso) {
      throw const AppException('Apri un nuovo link di recupero.');
    }
    await traduciErrori(
      () => _client.auth.updateUser(UserAttributes(password: password)),
    );
    await _preferenze.remove(_chiaveRecupero);
  }

  @override
  Future<void> signIn({required String email, required String password}) {
    return traduciErrori(
      () => _client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      ),
    );
  }

  @override
  Future<void> signOut() => traduciErrori(() => _client.auth.signOut());
}

/// Le preferenze devono essere già pronte: l'avvio le aspetta prima.
@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => SupabaseAuthRepository(
  ref.watch(supabaseClientProvider),
  ref.watch(preferenzeProvider).requireValue,
);
