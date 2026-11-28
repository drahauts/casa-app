import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_exception.dart';

/// Esegue [azione] e trasforma ogni errore di Supabase in un [AppException]
/// con il messaggio in italiano da mostrare all'utente.
Future<T> traduciErrori<T>(Future<T> Function() azione) async {
  try {
    return await azione();
  } on AppException {
    rethrow;
  } on AuthRetryableFetchException {
    // Supabase Auth la lancia quando la richiesta non arriva al server.
    throw AppException.nessunaConnessione;
  } on AuthException catch (e) {
    throw AppException.fromAuthCode(e.code);
  } on PostgrestException catch (e) {
    // P0001 = raise exception delle nostre RPC, con un messaggio fisso.
    if (e.code == 'P0001') throw AppException.fromRpcMessage(e.message);
    throw AppException.generico;
  } on StorageException catch (e) {
    if (e.statusCode == '413') throw AppException.fileTroppoGrande;
    if (e.statusCode == '415') throw AppException.formatoNonSupportato;
    throw AppException.generico;
  } on ClientException {
    // Errore di rete del pacchetto http (anche SocketException su mobile).
    throw AppException.nessunaConnessione;
  }
}
