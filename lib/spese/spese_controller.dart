import 'dart:async';

import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';
import 'spesa.dart';
import 'spese_repository.dart';

/// La lista delle spese da pagare della casa, condivisa da Dashboard,
/// Spese e modulo.
///
/// Le scritture **lanciano** [AppException]: la schermata che le chiama
/// mostra il messaggio. Se riescono, la lista si aggiorna in memoria, senza
/// rileggere tutto da Supabase.
class SpeseController extends ChangeNotifier {
  SpeseController({
    required this._repository,
    required this._homeId,
    this._adesso = DateTime.now,
    this.timeoutLettura = const Duration(seconds: 10),
  });

  final SpeseRepository _repository;
  final String _homeId;
  final DateTime Function() _adesso;
  final Duration timeoutLettura;

  List<Spesa> _spese = const [];
  List<Spesa> _pagate = const [];
  bool caricamentoPagate = false;
  String? errorePagate;
  List<Spesa> get tutte => [..._spese, ..._pagate];

  Future<void> caricaPagate() async {
    caricamentoPagate = true;
    try {
      _pagate = await _repository.pagate().timeout(timeoutLettura);
      errorePagate = null;
    } catch (_) {
      errorePagate = AppException.generico.messaggio;
    }
    caricamentoPagate = false;
    _avvisa();
  }

  bool _caricamento = true;
  String? _errore;
  bool _distrutto = false;

  /// Le spese da pagare, dalla scadenza più vicina.
  List<Spesa> get spese => _spese;

  /// True finché la prima lettura non è finita.
  bool get caricamento => _caricamento;

  /// L'errore dell'ultima lettura, oppure null.
  String? get errore => _errore;

  DateTime get oggi => _adesso();

  Future<void> carica() async {
    try {
      _imposta(await _repository.daPagare().timeout(timeoutLettura));
      _errore = null;
    } on TimeoutException {
      _errore = AppException.nessunaConnessione.messaggio;
    } on AppException catch (e) {
      _errore = e.messaggio;
    } catch (_) {
      _errore = AppException.generico.messaggio;
    } finally {
      _caricamento = false;
      _avvisa();
    }
  }

  Future<Spesa> crea(BozzaSpesa bozza) async {
    final nuova = await _repository.crea(_homeId, bozza);
    _imposta([..._spese, nuova]);
    _avvisa();
    return nuova;
  }

  Future<Spesa> modifica(Spesa spesa, BozzaSpesa bozza) async {
    // Spec §7.4: quando l'utente scrive l'importo vero, non è più stimato.
    final stimato = spesa.importoStimato && bozza.importo == spesa.importo;
    final nuova = await _repository.modifica(
      spesa.id,
      bozza,
      importoStimato: stimato,
    );
    if (nuova.pagata) {
      _pagate = [..._pagate.where((s) => s.id != nuova.id), nuova];
    }
    _imposta([..._senza(spesa.id), nuova]);
    _avvisa();
    return nuova;
  }

  Future<void> elimina(Spesa spesa) async {
    await _repository.elimina(spesa.id);
    _pagate = _pagate.where((s) => s.id != spesa.id).toList();
    _imposta(_senza(spesa.id));
    _avvisa();
  }

  Future<Spesa> segnaPagata(Spesa spesa) async {
    final pagata = await _repository.segnaPagata(spesa.id);
    _pagate = [..._pagate.where((s) => s.id != spesa.id), pagata];
    _imposta(_senza(spesa.id));
    _avvisa();
    return pagata;
  }

  Future<Spesa> annullaPagata(Spesa spesa) async {
    final daPagare = await _repository.annullaPagata(spesa.id);
    _pagate = _pagate.where((s) => s.id != spesa.id).toList();
    _imposta([..._senza(spesa.id), daPagare]);
    _avvisa();
    return daPagare;
  }

  List<Spesa> _senza(String id) => _spese.where((s) => s.id != id).toList();

  /// Tiene solo le spese da pagare, in ordine di scadenza e poi di titolo.
  void _imposta(List<Spesa> spese) {
    _spese = List.unmodifiable(
      spese.where((s) => !s.pagata).toList()..sort((a, b) {
        final perData = a.scadenza.compareTo(b.scadenza);
        return perData != 0 ? perData : a.titolo.compareTo(b.titolo);
      }),
    );
  }

  /// Una richiesta può finire dopo che la schermata è stata chiusa (per
  /// esempio dopo "Esci"): in quel caso non si avvisa più nessuno.
  void _avvisa() {
    if (!_distrutto) notifyListeners();
  }

  @override
  void dispose() {
    _distrutto = true;
    super.dispose();
  }
}
