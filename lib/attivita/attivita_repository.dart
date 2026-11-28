import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_exception.dart';
import '../core/supabase_errors.dart';
import 'attivita.dart';

abstract interface class AttivitaRepository {
  Future<List<Attivita>> aperte();
  Future<List<Attivita>> fatte();
  Future<Attivita> salva({
    String? id,
    required String titolo,
    String? descrizione,
    DateTime? scadenza,
  });
  Future<Attivita> segnaFatta(String id, {required bool fatta});
  Future<void> elimina(String id);
}

class SupabaseAttivitaRepository implements AttivitaRepository {
  SupabaseAttivitaRepository(this._client);

  final SupabaseClient _client;
  static const _tabella = 'tasks';

  @override
  Future<List<Attivita>> aperte() => traduciErrori(() async {
    final rows = await _client
        .from(_tabella)
        .select()
        .isFilter('fatta_il', null)
        .order('scadenza', ascending: true, nullsFirst: false)
        .order('creata_il', ascending: true);
    return rows.map(Attivita.fromJson).toList();
  });

  @override
  Future<List<Attivita>> fatte() => traduciErrori(() async {
    final rows = await _client
        .from(_tabella)
        .select()
        .not('fatta_il', 'is', null)
        .order('fatta_il', ascending: false);
    return rows.map(Attivita.fromJson).toList();
  });

  @override
  Future<Attivita> salva({
    String? id,
    required String titolo,
    String? descrizione,
    DateTime? scadenza,
  }) => traduciErrori(() async {
    final testoDescrizione = descrizione?.trim();
    final data = scadenza == null
        ? null
        : '${scadenza.year.toString().padLeft(4, '0')}-'
              '${scadenza.month.toString().padLeft(2, '0')}-'
              '${scadenza.day.toString().padLeft(2, '0')}';
    final valori = {
      'titolo': titolo.trim(),
      'descrizione': testoDescrizione == null || testoDescrizione.isEmpty
          ? null
          : testoDescrizione,
      'scadenza': data,
    };
    final row = id == null
        ? await _client.from(_tabella).insert(valori).select().single()
        : await _client
              .from(_tabella)
              .update(valori)
              .eq('id', id)
              .select()
              .maybeSingle();
    if (row == null) throw AppException.generico;
    return Attivita.fromJson(row);
  });

  @override
  Future<Attivita> segnaFatta(String id, {required bool fatta}) =>
      traduciErrori(() async {
        final row = await _client
            .from(_tabella)
            .update({
              'fatta_il': fatta
                  ? DateTime.now().toUtc().toIso8601String()
                  : null,
            })
            .eq('id', id)
            .select()
            .maybeSingle();
        if (row == null) throw AppException.generico;
        return Attivita.fromJson(row);
      });

  @override
  Future<void> elimina(String id) => traduciErrori(() async {
    await _client.from(_tabella).delete().eq('id', id);
  });
}
