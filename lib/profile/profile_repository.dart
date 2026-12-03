import 'dart:typed_data';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_exception.dart';
import '../core/supabase_client.dart';
import '../core/supabase_errors.dart';
import 'profile.dart';

part 'profile_repository.g.dart';

/// Il profilo dell'utente che ha fatto l'accesso, con la sua foto.
abstract interface class ProfileRepository {
  Future<Profile?> getMine();

  Future<Profile> saveMine({
    required String nome,
    Uint8List? foto,
    String? estensioneFoto,
  });

  /// URL firmato della foto, valido 1 ora (il bucket è privato).
  Future<String?> fotoUrl(String fotoPath);
}

class SupabaseProfileRepository implements ProfileRepository {
  SupabaseProfileRepository(this._client);

  final SupabaseClient _client;

  static const _bucket = 'avatars';

  /// Le estensioni accettate dal bucket, con il loro tipo MIME.
  static const _tipi = {
    'jpg': 'image/jpeg',
    'png': 'image/png',
    'webp': 'image/webp',
  };

  String get _uid {
    final id = _client.auth.currentUser?.id;
    if (id == null) throw AppException.generico;
    return id;
  }

  @override
  Future<Profile?> getMine() {
    return traduciErrori(() async {
      final id = _client.auth.currentUser?.id;
      if (id == null) return null;
      final riga = await _client
          .from('profiles')
          .select()
          .eq('id', id)
          .maybeSingle();
      return riga == null ? null : Profile.fromJson(riga);
    });
  }

  @override
  Future<Profile> saveMine({
    required String nome,
    Uint8List? foto,
    String? estensioneFoto,
  }) {
    return traduciErrori(() async {
      final uid = _uid;
      String? fotoPath;
      if (foto != null) {
        var estensione = (estensioneFoto ?? '').toLowerCase();
        if (estensione == 'jpeg') estensione = 'jpg';
        final tipo = _tipi[estensione];
        if (tipo == null) throw AppException.generico;
        fotoPath = '$uid/avatar.$estensione';
        await _client.storage
            .from(_bucket)
            .uploadBinary(
              fotoPath,
              foto,
              fileOptions: FileOptions(upsert: true, contentType: tipo),
            );
      }
      final riga = await _client
          .from('profiles')
          .upsert({'id': uid, 'nome': nome.trim(), 'foto_path': ?fotoPath})
          .select()
          .single();
      return Profile.fromJson(riga);
    });
  }

  @override
  Future<String?> fotoUrl(String fotoPath) {
    return traduciErrori(
      () => _client.storage.from(_bucket).createSignedUrl(fotoPath, 3600),
    );
  }
}

@Riverpod(keepAlive: true)
ProfileRepository profileRepository(Ref ref) =>
    SupabaseProfileRepository(ref.watch(supabaseClientProvider));
