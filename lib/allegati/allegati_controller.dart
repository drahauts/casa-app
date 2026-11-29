import 'package:flutter/foundation.dart';

import '../core/app_exception.dart';
import 'allegati_repository.dart';
import 'allegato.dart';
import 'file_scelto.dart';

class AllegatiController extends ChangeNotifier {
  AllegatiController({
    required this.repository,
    required this.tipo,
    this.proprietarioId,
    this.accodaNuovi = false,
  });

  final AllegatiRepository repository;
  final TipoProprietario tipo;
  final bool accodaNuovi;
  String? proprietarioId;
  List<Allegato> _salvati = [];
  final List<FileScelto> _inAttesa = [];
  Map<String, String> _miniature = {};
  bool _occupato = false;
  bool _distrutto = false;
  String? _errore;

  List<Allegato> get salvati => List.unmodifiable(_salvati);
  List<FileScelto> get inAttesa => List.unmodifiable(_inAttesa);
  Map<String, String> get miniature => Map.unmodifiable(_miniature);
  bool get occupato => _occupato;
  String? get errore => _errore;

  Future<void> carica() async {
    final id = proprietarioId;
    if (_occupato || id == null) return;
    await _esegui(() async {
      _salvati = await repository.di(tipo, id);
      await _aggiornaMiniature();
    });
  }

  Future<void> aggiungi(FileScelto file) async {
    if (_occupato) return;
    final id = proprietarioId;
    if (id == null || accodaNuovi) {
      _inAttesa.add(file);
      _avvisa();
      return;
    }
    await _esegui(() async {
      final allegato = await repository.carica(tipo, id, file);
      _salvati = [..._salvati, allegato];
      await _aggiornaMiniature();
    });
  }

  void togliInAttesa(FileScelto file) {
    if (_occupato) return;
    _inAttesa.remove(file);
    _avvisa();
  }

  Future<bool> elimina(Allegato allegato) async {
    if (_occupato) return false;
    var ok = false;
    await _esegui(() async {
      await repository.elimina(allegato);
      _salvati = _salvati.where((a) => a.id != allegato.id).toList();
      _miniature.remove(allegato.id);
      ok = true;
    });
    return ok;
  }

  Future<bool> collegaA(String proprietarioId) async {
    if (_occupato) return false;
    this.proprietarioId = proprietarioId;
    var ok = true;
    await _esegui(() async {
      while (_inAttesa.isNotEmpty) {
        final file = _inAttesa.first;
        try {
          final allegato = await repository.carica(tipo, proprietarioId, file);
          _salvati = [..._salvati, allegato];
          _inAttesa.removeAt(0);
        } catch (e) {
          _errore = e is AppException
              ? e.messaggio
              : AppException.generico.messaggio;
          ok = false;
          break;
        }
      }
      await _aggiornaMiniature();
    });
    return ok && _inAttesa.isEmpty;
  }

  /// L'URL firmato per aprire l'allegato, oppure null se non si riesce.
  Future<String?> url(Allegato allegato) async {
    final miniatura = _miniature[allegato.id];
    if (miniatura != null) return miniatura;
    try {
      final urls = await repository.urlFirmati([allegato.path]);
      return urls[allegato.path];
    } catch (_) {
      return null;
    }
  }

  /// Le miniature sono un di più: se non arrivano, l'allegato resta
  /// salvato e si vede l'icona al posto della foto.
  Future<void> _aggiornaMiniature() async {
    final foto = _salvati.where((a) => !a.pdf).toList();
    if (foto.isEmpty) {
      _miniature = {};
      return;
    }
    try {
      final urls = await repository.urlFirmati(
        foto.map((a) => a.path).toList(),
      );
      _miniature = {for (final a in foto) a.id: ?urls[a.path]};
    } catch (_) {
      // Niente miniature questa volta.
    }
  }

  Future<void> _esegui(Future<void> Function() operazione) async {
    _occupato = true;
    _errore = null;
    _avvisa();
    try {
      await operazione();
    } catch (e) {
      _errore = e is AppException
          ? e.messaggio
          : AppException.generico.messaggio;
    } finally {
      _occupato = false;
      _avvisa();
    }
  }

  void _avvisa() {
    if (!_distrutto) notifyListeners();
  }

  @override
  void dispose() {
    _distrutto = true;
    super.dispose();
  }
}
