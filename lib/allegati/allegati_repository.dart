import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../core/supabase_client.dart';
import '../core/supabase_errors.dart';
import 'allegato.dart';
import 'file_scelto.dart';

part 'allegati_repository.g.dart';

abstract interface class AllegatiRepository {
  Future<List<Allegato>> di(TipoProprietario tipo, String proprietarioId);
  Future<Allegato> carica(
    TipoProprietario tipo,
    String proprietarioId,
    FileScelto file,
  );
  Future<void> elimina(Allegato allegato);
  Future<void> eliminaCon(
    TipoProprietario tipo,
    String proprietarioId,
    Future<void> Function() eliminaRiga,
  );
  Future<Map<String, String>> urlFirmati(List<String> paths);
}

class SupabaseAllegatiRepository implements AllegatiRepository {
  SupabaseAllegatiRepository(
    this._client, {
    required this.homeId,
    String Function()? nuovoId,
  }) : _nuovoId = nuovoId ?? const Uuid().v4;

  final SupabaseClient _client;
  final String homeId;
  final String Function() _nuovoId;
  static const _tabella = 'attachments';
  static const _bucket = 'allegati';

  @override
  Future<List<Allegato>> di(TipoProprietario tipo, String proprietarioId) =>
      traduciErrori(() async {
        final rows = await _client
            .from(_tabella)
            .select()
            .eq(tipo.colonna, proprietarioId)
            .order('caricato_il', ascending: true);
        return rows.map(Allegato.fromJson).toList();
      });

  @override
  Future<Allegato> carica(
    TipoProprietario tipo,
    String proprietarioId,
    FileScelto file,
  ) => traduciErrori(() async {
    final id = _nuovoId();
    final path = '$homeId/$id.${file.estensione}';
    final row = await _client
        .from(_tabella)
        .insert({
          'id': id,
          'home_id': homeId,
          tipo.colonna: proprietarioId,
          'path': path,
          'nome_file': file.nome,
          'tipo_mime': file.tipoMime,
          'dimensione': file.byte.length,
        })
        .select()
        .single();
    try {
      await _client.storage
          .from(_bucket)
          .uploadBinary(
            path,
            file.byte,
            fileOptions: FileOptions(contentType: file.tipoMime),
          );
    } catch (_) {
      try {
        await _client.storage.from(_bucket).remove([path]);
      } catch (_) {}
      try {
        await _client.from(_tabella).delete().eq('id', id);
      } catch (_) {}
      rethrow;
    }
    return Allegato.fromJson(row);
  });

  @override
  Future<void> elimina(Allegato allegato) => traduciErrori(() async {
    await _client.storage.from(_bucket).remove([allegato.path]);
    await _client.from(_tabella).delete().eq('id', allegato.id);
  });

  @override
  Future<void> eliminaCon(
    TipoProprietario tipo,
    String proprietarioId,
    Future<void> Function() eliminaRiga,
  ) => traduciErrori(() async {
    final rows = await _client
        .from(_tabella)
        .select('path')
        .eq(tipo.colonna, proprietarioId);
    final paths = rows.map((r) => r['path'] as String).toList();
    if (paths.isNotEmpty) {
      await _client.storage.from(_bucket).remove(paths);
    }
    await eliminaRiga();
  });

  @override
  Future<Map<String, String>> urlFirmati(List<String> paths) =>
      traduciErrori(() async {
        if (paths.isEmpty) return {};
        final urls = await Future.wait(
          paths.map(
            (path) => _client.storage.from(_bucket).createSignedUrl(path, 3600),
          ),
        );
        return {for (var i = 0; i < paths.length; i++) paths[i]: urls[i]};
      });
}

/// Gli allegati di una Casa: i percorsi del bucket iniziano con il suo id.
/// Chi lo usa passa l'id della Casa attiva (vedi `sessioneCorrenteProvider`).
@Riverpod(keepAlive: true)
AllegatiRepository allegatiRepository(Ref ref, String homeId) =>
    SupabaseAllegatiRepository(
      ref.watch(supabaseClientProvider),
      homeId: homeId,
    );
