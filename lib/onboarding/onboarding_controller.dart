import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../auth/auth_repository.dart';
import '../core/app_exception.dart';
import '../home/home.dart';
import '../home/home_repository.dart';
import '../profile/profile_repository.dart';
import '../sessione/sessione.dart';

part 'onboarding_controller.g.dart';

/// I passi dell'onboarding, nell'ordine in cui si incontrano.
enum OnboardingStep {
  caricamento,
  benvenuto,
  account,
  registrazione,
  recupero,
  nuovaPassword,
  nome,
  foto,
  casa,
  completato,
}

/// Decide quale schermata mostrare e fa le operazioni dell'onboarding.
///
/// Il passo si calcola dallo stato (utente, profilo, casa), così chi chiude
/// l'app a metà riparte dal primo passo non completato.
///
/// Profilo, Casa attiva e numero di sessione non stanno qui: l'onboarding li
/// scrive nella [SessioneCorrente] (A6) e si occupa solo dei suoi passi.
class OnboardingController extends ChangeNotifier {
  OnboardingController({
    required this._auth,
    required this._profiles,
    required this._homes,
    required this._sessione,
    this.timeoutLettura = const Duration(seconds: 10),
  }) {
    _eventiAuth = _auth.eventi.listen(_riceviEvento, onError: _erroreCallback);
  }

  final AuthRepository _auth;
  final ProfileRepository _profiles;
  final HomeRepository _homes;
  final SessioneCorrente _sessione;
  final Duration timeoutLettura;
  late final StreamSubscription<EventoAuth> _eventiAuth;

  OnboardingStep _step = OnboardingStep.caricamento;
  bool _occupato = false;
  String? _errore;
  String? _avviso;
  String? _utenteLetto;
  String _emailRecupero = '';
  ProviderSocial? _socialInCorso;
  bool _eventoDaApplicare = false;
  bool _disposto = false;
  String? _nomeInBozza;

  OnboardingStep get step => _step;
  bool get occupato => _occupato;
  String? get errore => _errore;
  String? get avviso => _avviso;
  String get emailRecupero => _emailRecupero;
  ProviderSocial? get socialInCorso => _socialInCorso;
  String? get nomeInBozza => _nomeInBozza;

  Future<void> avvia() => _esegui(_ricalcola);

  void vaiAdAccount() => _mostra(OnboardingStep.account);

  void vaiARegistrazione() => _mostra(OnboardingStep.registrazione);

  void vaiARecupero(String email) {
    if (_occupato) return;
    _emailRecupero = email.trim();
    _mostra(OnboardingStep.recupero);
  }

  void _mostra(OnboardingStep passo) {
    if (_occupato) return;
    _errore = null;
    _avviso = null;
    _step = passo;
    notifyListeners();
  }

  Future<void> registrati(String email, String password) => _esegui(() async {
    await _auth.signUp(email: email, password: password);
    // Un account nuovo non ha ancora profilo né casa: niente da rileggere.
    // Così, se la rete cade subito dopo, non si resta bloccati qui.
    _sessione.nuova();
    if (_auth.currentUserId == null) {
      _step = OnboardingStep.account;
      _avviso = 'Se la registrazione va a buon fine, riceverai un link per confermare l’email.';
      return;
    }
    _utenteLetto = _auth.currentUserId;
    _step = OnboardingStep.nome;
  });

  Future<void> accedi(String email, String password) => _esegui(() async {
    await _auth.signIn(email: email, password: password);
    _sessione.nuova();
    _step = OnboardingStep.caricamento;
    await _ricalcola();
  });

  Future<void> accediCon(ProviderSocial provider) => _esegui(() async {
    _socialInCorso = provider;
    notifyListeners();
    try {
      final esito = await _auth.signInSocial(provider);
      if (esito != EsitoSocial.autenticato) return;
      if (_auth.currentUserId == null) throw AppException.generico;
      _sessione.nuova();
      _step = OnboardingStep.caricamento;
      await _ricalcola();
    } finally {
      _socialInCorso = null;
    }
  });

  Future<void> inviaLinkRecupero(String email) => _esegui(() async {
    if (_step != OnboardingStep.recupero) return;
    await _auth.inviaLinkRecupero(email.trim());
    _avviso = 'Se l’indirizzo è associato a un account, riceverai un link per cambiare la password.';
  });

  Future<void> aggiornaPassword(String password) => _esegui(() async {
    if (_step != OnboardingStep.nuovaPassword || !_auth.recuperoInCorso) {
      throw const AppException('Apri un nuovo link di recupero.');
    }
    await _auth.aggiornaPassword(password);
    _sessione.nuova();
    _step = OnboardingStep.caricamento;
    await _ricalcola();
  });

  void _riceviEvento(EventoAuth evento) {
    final uid = _auth.currentUserId;
    if (_disposto) return;
    if (evento == EventoAuth.uscita && uid != null) return;
    if (evento != EventoAuth.recupero && uid == _utenteLetto) return;
    _eventoDaApplicare = true;
    if (!_occupato) unawaited(_applicaEvento());
  }

  Future<void> _applicaEvento() async {
    _eventoDaApplicare = false;
    if (_auth.currentUserId == _utenteLetto &&
        (!_auth.recuperoInCorso || _step == OnboardingStep.nuovaPassword)) {
      return;
    }
    await _esegui(() async {
      _sessione.nuova();
      _nomeInBozza = null;
      _step = OnboardingStep.caricamento;
      await _ricalcola();
    });
  }

  void _erroreCallback(Object errore, StackTrace traccia) {
    if (_disposto || _auth.currentUserId != null) return;
    _step = OnboardingStep.account;
    _errore = errore is AppException
        ? errore.messaggio
        : 'Il link di accesso o recupero non è valido. Riprova.';
    notifyListeners();
  }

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

  Future<void> creaCasa(String nome) =>
      _esegui(() => _entraInCasa(() => _homes.create(nome)));

  Future<void> entraConCodice(String codice) =>
      _esegui(() => _entraInCasa(() => _homes.join(codice)));

  /// Usa la casa restituita dalla RPC, senza rileggerla: se la rete cade
  /// subito dopo, l'utente arriva comunque alla Home.
  /// Se il server dice "Fai già parte di una casa" (per esempio la risposta
  /// di un tentativo precedente si è persa), si ricarica lo stato.
  Future<void> _entraInCasa(Future<Home> Function() azione) async {
    try {
      _sessione.impostaCasaAttiva(await azione());
      _step = OnboardingStep.completato;
    } on AppException catch (e) {
      if (e.messaggio != AppException.giaInUnaCasa.messaggio) rethrow;
      await _ricalcola();
      if (_sessione.attuale.casaAttiva == null) rethrow;
    }
  }

  Future<void> esci() => _esegui(() async {
    await _auth.signOut();
    _sessione.nuova();
    _utenteLetto = null;
    _nomeInBozza = null;
    _emailRecupero = '';
    _step = OnboardingStep.benvenuto;
  });

  /// Calcola il passo dallo stato salvato su Supabase.
  Future<void> _ricalcola() async {
    final uid = _auth.currentUserId;
    if (uid == null) {
      _utenteLetto = null;
      _sessione.svuota();
      _step = OnboardingStep.benvenuto;
      return;
    }
    if (_auth.recuperoInCorso) {
      _utenteLetto = uid;
      _step = OnboardingStep.nuovaPassword;
      return;
    }
    _utenteLetto = uid;
    final profilo = await _profiles.getMine().timeout(timeoutLettura);
    if (uid != _auth.currentUserId || _auth.recuperoInCorso) return;
    if (profilo == null) {
      _sessione.svuota();
      _step = OnboardingStep.nome;
      return;
    }
    // Oggi il database restituisce una sola Casa: diventa la Casa attiva.
    final casa = await _homes.getMine().timeout(timeoutLettura);
    if (uid != _auth.currentUserId || _auth.recuperoInCorso) return;
    _sessione
      ..impostaProfilo(profilo)
      ..impostaCasaAttiva(casa);
    _step = casa == null ? OnboardingStep.casa : OnboardingStep.completato;
  }

  /// Una sola operazione alla volta: una seconda chiamata mentre la prima
  /// è in corso viene ignorata (niente doppie richieste da un doppio tocco).
  /// Se l'operazione fallisce, il passo non cambia e [errore] ha il messaggio.
  Future<void> _esegui(Future<void> Function() operazione) async {
    if (_occupato || _disposto) return;
    _occupato = true;
    _errore = null;
    _avviso = null;
    notifyListeners();
    try {
      await operazione();
    } on TimeoutException {
      _errore = AppException.nessunaConnessione.messaggio;
    } on AppException catch (e) {
      _errore = e.messaggio;
    } catch (_) {
      _errore = AppException.generico.messaggio;
    } finally {
      _occupato = false;
      if (!_disposto) {
        notifyListeners();
        if (_eventoDaApplicare) await _applicaEvento();
      }
    }
  }

  @override
  void dispose() {
    _disposto = true;
    unawaited(_eventiAuth.cancel());
    super.dispose();
  }
}

/// L'onboarding dell'app, con i repository e la sessione dai provider.
@Riverpod(keepAlive: true)
OnboardingController onboardingController(Ref ref) {
  final controller = OnboardingController(
    auth: ref.watch(authRepositoryProvider),
    profiles: ref.watch(profileRepositoryProvider),
    homes: ref.watch(homeRepositoryProvider),
    sessione: ref.watch(sessioneCorrenteProvider.notifier),
  );
  ref.onDispose(controller.dispose);
  return controller;
}
