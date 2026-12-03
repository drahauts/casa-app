import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/app_exception.dart';
import '../core/supabase_client.dart';
import '../core/supabase_errors.dart';
import 'spesa.dart';

part 'spese_repository.g.dart';

/// Le spese della casa. La RLS fa vedere solo quelle della casa dell'utente.
abstract interface class SpeseRepository {
  /// Le spese non ancora pagate, dalla scadenza più vicina.
  Future<List<Spesa>> daPagare();

  /// Le spese pagate, dalla più recente (per lo Storico).
  Future<List<Spesa>> pagate();

  /// Le spese collegate a un'attività, per scadenza.
  Future<List<Spesa>> collegateA(String attivitaId);

  Future<Spesa> crea(String homeId, BozzaSpesa bozza);

  /// [importoStimato] è il valore da salvare: torna a false quando
  /// l'utente scrive l'importo vero.
  Future<Spesa> modifica(
    String id,
    BozzaSpesa bozza, {
    required bool importoStimato,
  });

  Future<void> elimina(String id);

  /// RPC `segna_pagata`: chi paga è sempre l'utente che ha fatto l'accesso.
  Future<Spesa> segnaPagata(String id);

  /// RPC `annulla_pagata`.
  Future<Spesa> annullaPagata(String id);
}

class SupabaseSpeseRepository implements SpeseRepository {
  SupabaseSpeseRepository(this._client);

  final SupabaseClient _client;

  static const _tabella = 'expenses';

  @override
  Future<List<Spesa>> daPagare() {
    return traduciErrori(() async {
      final righe = await _client
          .from(_tabella)
          .select()
          .isFilter('pagata_il', null)
          .order('scadenza', ascending: true)
          .order('titolo', ascending: true);
      return righe.map(Spesa.fromJson).toList();
    });
  }

  @override
  Future<List<Spesa>> pagate() {
    return traduciErrori(() async {
      final righe = await _client
          .from(_tabella)
          .select()
          .not('pagata_il', 'is', null)
          .order('pagata_il', ascending: false);
      return righe.map(Spesa.fromJson).toList();
    });
  }

  @override
  Future<List<Spesa>> collegateA(String attivitaId) {
    return traduciErrori(() async {
      final righe = await _client
          .from(_tabella)
          .select()
          .eq('attivita_id', attivitaId)
          .order('scadenza', ascending: true);
      return righe.map(Spesa.fromJson).toList();
    });
  }

  @override
  Future<Spesa> crea(String homeId, BozzaSpesa bozza) {
    return traduciErrori(() async {
      final riga = await _client
          .from(_tabella)
          .insert({...bozza.toJson(), 'home_id': homeId})
          .select()
          .single();
      return Spesa.fromJson(riga);
    });
  }

  @override
  Future<Spesa> modifica(
    String id,
    BozzaSpesa bozza, {
    required bool importoStimato,
  }) {
    return traduciErrori(() async {
      // maybeSingle: se l'altra persona l'ha appena cancellata, nessuna riga.
      final riga = await _client
          .from(_tabella)
          .update({...bozza.toJson(), 'importo_stimato': importoStimato})
          .eq('id', id)
          .select()
          .maybeSingle();
      if (riga == null) throw AppException.spesaNonTrovata;
      return Spesa.fromJson(riga);
    });
  }

  @override
  Future<void> elimina(String id) {
    return traduciErrori(() async {
      final righe = await _client
          .from(_tabella)
          .delete()
          .eq('id', id)
          .select('id');
      if (righe.isEmpty) throw AppException.spesaNonTrovata;
    });
  }

  @override
  Future<Spesa> segnaPagata(String id) => _rpc('segna_pagata', id);

  @override
  Future<Spesa> annullaPagata(String id) => _rpc('annulla_pagata', id);

  Future<Spesa> _rpc(String funzione, String id) {
    return traduciErrori(() async {
      final riga = await _client.rpc(funzione, params: {'p_id': id});
      return Spesa.fromJson(Map<String, dynamic>.from(riga as Map));
    });
  }
}

@Riverpod(keepAlive: true)
SpeseRepository speseRepository(Ref ref) =>
    SupabaseSpeseRepository(ref.watch(supabaseClientProvider));
