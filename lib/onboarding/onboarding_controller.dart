import 'package:flutter/foundation.dart';

import '../auth/auth_repository.dart';
import '../core/app_exception.dart';
import '../home/home.dart';
import '../home/home_repository.dart';
import '../profile/profile.dart';
import '../profile/profile_repository.dart';

/// I passi dell'onboarding, nell'ordine in cui si incontrano.
enum OnboardingStep { caricamento, benvenuto, account, nome, foto, casa, completato }

/// Decide quale schermata mostrare e fa le operazioni dell'onboarding.
///
/// Il passo si calcola dallo stato (utente, profilo, casa), così chi chiude
/// l'app a metà riparte dal primo passo non completato.
class OnboardingController extends ChangeNotifier {
  OnboardingController({
    required this._auth,
    required this._profiles,
    required this._homes,
  });

  final AuthRepository _auth;
  final ProfileRepository _profiles;
  final HomeRepository _homes;

  OnboardingStep _step = OnboardingStep.caricamento;
  bool _occupato = false;
  String? _errore;
  Profile? _profilo;
  Home? _casa;
  String? _nomeInBozza;

  OnboardingStep get step => _step;
  bool get occupato => _occupato;
  String? get errore => _errore;
  Profile? get profilo => _profilo;
  Home? get casa => _casa;
  String? get nomeInBozza => _nomeInBozza;

  /// Serve alla Home per mostrare la foto del profilo.
  Future<String?> fotoUrl(String fotoPath) => _profiles.fotoUrl(fotoPath);

  Future<void> avvia() => _esegui(_ricalcola);

  void vaiAdAccount() {
    _errore = null;
    _step = OnboardingStep.account;
    notifyListeners();
  }

  Future<void> registrati(String email, String password) => _esegui(() async {
        await _auth.signUp(email: email, password: password);
        await _ricalcola();
      });

  Future<void> accedi(String email, String password) => _esegui(() async {
        await _auth.signIn(email: email, password: password);
        await _ricalcola();
      });

  /// Il nome resta solo in memoria: si salva insieme alla foto.
  void impostaNome(String nome) {
    _errore = null;
    _nomeInBozza = nome.trim();
    _step = OnboardingStep.foto;
    notifyListeners();
  }

  Future<void> salvaProfilo({Uint8List? foto, String? estensioneFoto}) =>
      _esegui(() async {
        final nome = _nomeInBozza;
        if (nome == null || nome.isEmpty) {
          // Non dovrebbe succedere: si torna al passo del nome.
          _step = OnboardingStep.nome;
          return;
        }
        await _profiles.saveMine(
          nome: nome,
          foto: foto,
          estensioneFoto: estensioneFoto,
        );
        await _ricalcola();
      });

  Future<void> creaCasa(String nome) => _esegui(() async {
        await _homes.create(nome);
        await _ricalcola();
      });

  Future<void> entraConCodice(String codice) => _esegui(() async {
        await _homes.join(codice);
        await _ricalcola();
      });

  Future<void> esci() => _esegui(() async {
        await _auth.signOut();
        _profilo = null;
        _casa = null;
        _nomeInBozza = null;
        _step = OnboardingStep.benvenuto;
      });

  /// Calcola il passo dallo stato salvato su Supabase.
  Future<void> _ricalcola() async {
    if (_auth.currentUserId == null) {
      _profilo = null;
      _casa = null;
      _step = OnboardingStep.benvenuto;
      return;
    }
    final profilo = await _profiles.getMine();
    if (profilo == null) {
      _profilo = null;
      _casa = null;
      _step = OnboardingStep.nome;
      return;
    }
    final casa = await _homes.getMine();
    _profilo = profilo;
    _casa = casa;
    _step = casa == null ? OnboardingStep.casa : OnboardingStep.completato;
  }

  /// Una sola operazione alla volta: una seconda chiamata mentre la prima
  /// è in corso viene ignorata (niente doppie richieste da un doppio tocco).
  /// Se l'operazione fallisce, il passo non cambia e [errore] ha il messaggio.
  Future<void> _esegui(Future<void> Function() operazione) async {
    if (_occupato) return;
    _occupato = true;
    _errore = null;
    notifyListeners();
    try {
      await operazione();
    } on AppException catch (e) {
      _errore = e.messaggio;
    } catch (_) {
      _errore = AppException.generico.messaggio;
    } finally {
      _occupato = false;
      notifyListeners();
    }
  }
}
