import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/supabase_client.dart';
import '../core/supabase_errors.dart';
import 'home.dart';

part 'home_repository.g.dart';

/// La casa dell'utente: si crea o ci si entra solo tramite le RPC.
abstract interface class HomeRepository {
  Future<Home?> getMine();

  /// RPC `create_home`.
  Future<Home> create(String nome);

  /// RPC `join_home`.
  Future<Home> join(String codice);
}

class SupabaseHomeRepository implements HomeRepository {
  SupabaseHomeRepository(this._client);

  final SupabaseClient _client;

  @override
  Future<Home?> getMine() {
    return traduciErrori(() async {
      // La RLS mostra solo la casa dell'utente: al massimo una riga.
      final riga = await _client.from('homes').select().maybeSingle();
      return riga == null ? null : Home.fromJson(riga);
    });
  }

  @override
  Future<Home> create(String nome) {
    return traduciErrori(() async {
      final riga = await _client.rpc('create_home', params: {'p_nome': nome});
      return Home.fromJson(Map<String, dynamic>.from(riga as Map));
    });
  }

  @override
  Future<Home> join(String codice) {
    return traduciErrori(() async {
      final riga = await _client.rpc('join_home', params: {'p_codice': codice});
      return Home.fromJson(Map<String, dynamic>.from(riga as Map));
    });
  }
}

@Riverpod(keepAlive: true)
HomeRepository homeRepository(Ref ref) =>
    SupabaseHomeRepository(ref.watch(supabaseClientProvider));
