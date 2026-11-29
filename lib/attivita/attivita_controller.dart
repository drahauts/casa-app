import 'dart:async';

import 'package:flutter/foundation.dart';

import '../allegati/allegati_repository.dart';
import '../allegati/allegato.dart';
import '../core/app_exception.dart';
import 'attivita.dart';
import 'attivita_repository.dart';

class AttivitaController extends ChangeNotifier {
  AttivitaController({
    required this.repository,
    required this.allegati,
    this.timeoutLettura = const Duration(seconds: 10),
    this.adesso = DateTime.now,
  });

  final DateTime Function() adesso;
  DateTime get oggi => adesso();
  final AttivitaRepository repository;
  final AllegatiRepository allegati;
  final Duration timeoutLettura;
  List<Attivita> _aperte = [];
  List<Attivita> _completate = [];
  List<Attivita> get completate => List.unmodifiable(_completate);
  bool _caricamentoCompletate = false;
  bool get caricamentoCompletate => _caricamentoCompletate;
  bool _completateCaricate = false;
  bool get completateCaricate => _completateCaricate;
  String? _erroreCompletate;
  String? get erroreCompletate => _erroreCompletate;
  Future<void>? _richiestaCompletate;
  int _versioneDati = 0;

  Future<void> caricaCompletate() =>
      _richiestaCompletate ??= _leggiCompletate();

  Future<void> _leggiCompletate() async {
    _caricamentoCompletate = true;
    _avvisa();
    try {
      // Una risposta iniziata prima di una scrittura non deve ripristinare dati vecchi.
      int versione;
      List<Attivita> lette;
      do {
        versione = _versioneDati;
        lette = await repository.fatte().timeout(timeoutLettura);
      } while (versione != _versioneDati && !_distrutto);
      if (_distrutto) return;
      _completate = List.of(lette);
      _completateCaricate = true;
      _erroreCompletate = null;
    } catch (e) {
      _erroreCompletate = _messaggio(e);
    } finally {
      _caricamentoCompletate = false;
      _richiestaCompletate = null;
      _avvisa();
    }
  }

  bool _caricamento = true;
  bool _occupato = false;
  bool _distrutto = false;
  String? _errore;

  List<Attivita> get aperte => List.unmodifiable(_aperte);
  bool get caricamento => _caricamento;
  bool get occupato => _occupato;
  String? get errore => _errore;

  Future<void> carica() async {
    try {
      _aperte = _ordina(await repository.aperte().timeout(timeoutLettura));
      _errore = null;
    } catch (e) {
      // Se c'era già una lista la teniamo: meglio dati vecchi che una
      // pagina vuota con "Nessuna attività".
      _errore = _messaggio(e);
    } finally {
      _caricamento = false;
      _avvisa();
    }
  }

  Future<SalvataggioAttivita?> salva({
    String? id,
    required String titolo,
    String? descrizione,
    DateTime? scadenza,
    String? assegnataA,
    bool soloAssegnatario = false,
    PrioritaAttivita? priorita,
    int? inizioMinuti,
    int? fineMinuti,
  }) async {
    if (_occupato) return null;
    SalvataggioAttivita? esito;
    await _esegui(() async {
      final risultato = await repository.salva(
        id: id,
        titolo: titolo,
        descrizione: descrizione,
        scadenza: scadenza,
        assegnataA: assegnataA,
        soloAssegnatario: soloAssegnatario,
        priorita: priorita,
        inizioMinuti: inizioMinuti,
        fineMinuti: fineMinuti,
      );
      esito = risultato;
      final visibile = risultato.visibile;
      _completate = [
        ..._completate.where((a) => a.id != risultato.id),
        if (visibile != null && visibile.fatta) visibile,
      ];
      _aperte = _ordina([
        ..._aperte.where((a) => a.id != risultato.id),
        if (visibile != null && !visibile.fatta) visibile,
      ]);
    });
    return esito;
  }

  Future<bool> segnaFatta(Attivita attivita) =>
      _cambiaStato(attivita, fatta: true);
  Future<bool> annullaFatta(Attivita attivita) =>
      _cambiaStato(attivita, fatta: false);
  Future<bool> riapri(Attivita attivita) =>
      _cambiaStato(attivita, fatta: false);

  Future<bool> _cambiaStato(Attivita attivita, {required bool fatta}) async {
    if (_occupato) return false;
    final prima = _aperte;
    if (fatta) _aperte = _aperte.where((a) => a.id != attivita.id).toList();
    _avvisa();
    var ok = false;
    await _esegui(() async {
      final aggiornata = await repository.segnaFatta(attivita.id, fatta: fatta);
      _completate = [
        ..._completate.where((a) => a.id != attivita.id),
        if (fatta) aggiornata,
      ];
      _aperte = fatta
          ? _aperte.where((a) => a.id != attivita.id).toList()
          : _ordina([..._aperte.where((a) => a.id != attivita.id), aggiornata]);
      ok = true;
    });
    if (!ok) _aperte = prima;
    _avvisa();
    return ok;
  }

  Future<bool> elimina(Attivita attivita) async {
    if (_occupato) return false;
    var ok = false;
    await _esegui(() async {
      await allegati.eliminaCon(
        TipoProprietario.attivita,
        attivita.id,
        () => repository.elimina(attivita.id),
      );
      _aperte = _aperte.where((a) => a.id != attivita.id).toList();
      _completate = _completate.where((a) => a.id != attivita.id).toList();
      ok = true;
    });
    return ok;
  }

  Future<void> _esegui(Future<void> Function() azione) async {
    if (_occupato) return;
    _occupato = true;
    _errore = null;
    _avvisa();
    try {
      await azione();
      _versioneDati++;
    } catch (e) {
      _errore = _messaggio(e);
    } finally {
      _occupato = false;
      _avvisa();
    }
  }

  List<Attivita> _ordina(List<Attivita> lista) => List.of(lista)
    ..sort((a, b) {
      final da = a.scadenza;
      final db = b.scadenza;
      if (da == null && db != null) return 1;
      if (da != null && db == null) return -1;
      final confronto = da?.compareTo(db ?? da) ?? 0;
      if (confronto != 0) return confronto;
      final oraA = a.inizioMinuti ?? a.fineMinuti ?? 1440;
      final oraB = b.inizioMinuti ?? b.fineMinuti ?? 1440;
      return oraA == oraB
          ? a.creataIl.compareTo(b.creataIl)
          : oraA.compareTo(oraB);
    });

  String _messaggio(Object e) => e is AppException
      ? e.messaggio
      : e is TimeoutException
      ? AppException.nessunaConnessione.messaggio
      : AppException.generico.messaggio;
  void _avvisa() {
    if (!_distrutto) notifyListeners();
  }

  @override
  void dispose() {
    _distrutto = true;
    super.dispose();
  }
}
