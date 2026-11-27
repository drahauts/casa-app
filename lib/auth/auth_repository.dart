import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_errors.dart';

/// Registrazione, accesso e uscita.
abstract interface class AuthRepository {
  /// L'id dell'utente che ha fatto l'accesso, o null.
  String? get currentUserId;

  Future<void> signUp({required String email, required String password});
  Future<void> signIn({required String email, required String password});
  Future<void> signOut();
}

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);

  final SupabaseClient _client;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  @override
  Future<void> signUp({required String email, required String password}) {
    return traduciErrori(
      () => _client.auth.signUp(email: email.trim(), password: password),
    );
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
