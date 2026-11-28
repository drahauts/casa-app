import 'package:flutter/foundation.dart';

import '../attivita/attivita.dart';
import '../attivita/attivita_repository.dart';
import '../core/app_exception.dart';
import '../spese/spesa.dart';
import '../spese/spese_repository.dart';
import 'voce_storico.dart';

/// Lo Storico: legge spese pagate e attività fatte e le filtra nell'app
/// (i dati di una casa sono pochi: qualche centinaio di righe l'anno).
class StoricoController extends ChangeNotifier {
  StoricoController({
    required this.spese,
    required this.attivita,
    DateTime Function()? oggi,
  }) : _oggi = oggi ?? DateTime.now;

  final SpeseRepository spese;
  final AttivitaRepository attivita;
  final DateTime Function() _oggi;

  List<VoceStorico> _voci = [];
  FiltriStorico _filtri = const FiltriStorico();
  bool _caricamento = true;
  bool _distrutto = false;
  String? _errore;

  List<VoceStorico> get risultati =>
      filtraStorico(_voci, _filtri, oggi: _oggi());
  FiltriStorico get filtri => _filtri;

  /// Nessuna voce prima dei filtri: lo Storico è proprio vuoto.
  bool get vuoto => _voci.isEmpty;
  bool get caricamento => _caricamento;
  String? get errore => _errore;

  Future<void> carica() async {
    try {
      // Le due letture partono insieme; Future.wait lancia il primo errore.
      final risposte = await Future.wait<List<Object>>([
        spese.pagate(),
        attivita.fatte(),
      ]);
      _voci = [
        for (final s in risposte[0].cast<Spesa>()) VoceSpesa(s),
        for (final a in risposte[1].cast<Attivita>()) VoceAttivita(a),
      ];
      _errore = null;
    } catch (e) {
      _errore = _messaggio(e);
    } finally {
      _caricamento = false;
      _avvisa();
    }
  }

  void cambiaFiltri(FiltriStorico filtri) {
    _filtri = filtri;
    _avvisa();
  }

  String _messaggio(Object e) =>
      e is AppException ? e.messaggio : AppException.generico.messaggio;

  void _avvisa() {
    if (!_distrutto) notifyListeners();
  }

  @override
  void dispose() {
    _distrutto = true;
    super.dispose();
  }
}
