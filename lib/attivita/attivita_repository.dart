import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_exception.dart';
import '../core/supabase_client.dart';
import '../core/supabase_errors.dart';
import 'attivita.dart';

part 'attivita_repository.g.dart';

abstract interface class AttivitaRepository {
  Future<List<Attivita>> aperte();
  Future<List<Attivita>> fatte();
  Future<Map<String, String>> nomiMembri();
  Future<SalvataggioAttivita> salva({
    String? id,
    required String titolo,
    String? descrizione,
    DateTime? scadenza,
    String? assegnataA,
    bool soloAssegnatario = false,
    PrioritaAttivita? priorita,
    int? inizioMinuti,
    int? fineMinuti,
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
  Future<Map<String, String>> nomiMembri() => traduciErrori(() async {
    // Le policy di profiles espongono solo i profili della propria casa.
    final profili = await _client
        .from('profiles')
        .select('id, nome')
        .order('nome');
    return {
      for (final riga in profili) riga['id'] as String: riga['nome'] as String,
    };
  });

  @override
  Future<SalvataggioAttivita> salva({
    String? id,
    required String titolo,
    String? descrizione,
    DateTime? scadenza,
    String? assegnataA,
    bool soloAssegnatario = false,
    PrioritaAttivita? priorita,
    int? inizioMinuti,
    int? fineMinuti,
  }) => traduciErrori(() async {
    final testoDescrizione = descrizione?.trim();
    final data = scadenza == null
        ? null
        : '${scadenza.year.toString().padLeft(4, '0')}-'
              '${scadenza.month.toString().padLeft(2, '0')}-'
              '${scadenza.day.toString().padLeft(2, '0')}';
    final row = await _client.rpc<Map<String, dynamic>>(
      'salva_attivita',
      params: {
        'p_id': id,
        'p_titolo': titolo.trim(),
        'p_descrizione': testoDescrizione == null || testoDescrizione.isEmpty
            ? null
            : testoDescrizione,
        'p_scadenza': data,
        'p_assegnata_a': assegnataA,
        'p_solo_assegnatario': soloAssegnatario,
        'p_priorita': priorita?.name,
        'p_inizio_minuti': inizioMinuti,
        'p_fine_minuti': fineMinuti,
      },
    );
    return (
      id: row['id'] as String,
      visibile: row.containsKey('titolo') ? Attivita.fromJson(row) : null,
    );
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
    final row = await _client
        .from(_tabella)
        .delete()
        .eq('id', id)
        .select('id')
        .maybeSingle();
    if (row == null) throw AppException.attivitaNonAccessibile;
  });
}

@Riverpod(keepAlive: true)
AttivitaRepository attivitaRepository(Ref ref) =>
    SupabaseAttivitaRepository(ref.watch(supabaseClientProvider));
