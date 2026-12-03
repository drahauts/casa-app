import 'dart:async';
import 'dart:typed_data';

import 'package:casa/allegati/allegati_repository.dart';
import 'package:casa/allegati/allegato.dart';
import 'package:casa/allegati/file_scelto.dart';
import 'package:casa/allegati/sceglitore_file.dart';
import 'package:casa/attivita/attivita.dart';
import 'package:casa/attivita/attivita_repository.dart';
import 'package:casa/core/app_exception.dart';
import 'package:casa/core/orologio.dart';
import 'package:casa/auth/auth_repository.dart';
import 'package:casa/home/home.dart';
import 'package:casa/home/home_repository.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/profile/profile.dart';
import 'package:casa/profile/profile_repository.dart';
import 'package:casa/sessione/sessione.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/spese/spese_repository.dart';
import 'package:flutter/widgets.dart' show Size, Widget;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart' show WidgetTester, addTearDown;

/// Fake dei repository per i test: niente rete, stato in memoria.
///
/// Ogni fake:
/// * parte da uno stato iniziale scelto dal test;
/// * conta le chiamate;
/// * lancia [errore] se impostato (scritture) e [erroreLettura] nelle letture;
/// * aspetta [attesa] se impostata (per simulare una richiesta lenta).

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.userId, this.errore, this.idDopoAccesso = 'u1'});

  String? userId;
  Object? errore;
  Completer<void>? attesa;
  final String idDopoAccesso;

  int signUpChiamate = 0;
  int signInChiamate = 0;
  int signOutChiamate = 0;
  bool confermaEmailRichiesta = false;
  final _eventi = StreamController<EventoAuth>.broadcast(sync: true);
  EsitoSocial esitoSocial = EsitoSocial.autenticato;
  ProviderSocial? ultimoProvider;
  String? emailRecupero;
  String? nuovaPassword;

  @override
  bool recuperoInCorso = false;

  @override
  Stream<EventoAuth> get eventi => _eventi.stream;

  void notifica(EventoAuth evento) => _eventi.add(evento);

  @override
  String? get currentUserId => userId;

  Future<void> _lavora() async {
    if (attesa != null) await attesa!.future;
    if (errore != null) throw errore!;
  }

  @override
  Future<void> signUp({required String email, required String password}) async {
    signUpChiamate++;
    await _lavora();
    if (!confermaEmailRichiesta) userId = idDopoAccesso;
  }

  @override
  Future<EsitoSocial> signInSocial(ProviderSocial provider) async {
    ultimoProvider = provider;
    await _lavora();
    if (esitoSocial == EsitoSocial.autenticato) {
      userId = idDopoAccesso;
      notifica(EventoAuth.accesso);
    }
    return esitoSocial;
  }

  @override
  Future<void> inviaLinkRecupero(String email) async {
    await _lavora();
    emailRecupero = email;
  }

  @override
  Future<void> aggiornaPassword(String password) async {
    await _lavora();
    nuovaPassword = password;
    recuperoInCorso = false;
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    signInChiamate++;
    await _lavora();
    userId = idDopoAccesso;
  }

  @override
  Future<void> signOut() async {
    signOutChiamate++;
    await _lavora();
    userId = null;
    recuperoInCorso = false;
  }
}

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({this.profilo, this.errore});

  Profile? profilo;
  Object? errore;
  Object? erroreLettura;
  Completer<void>? attesaLettura;
  Completer<void>? attesaFoto;
  Object? erroreFoto;

  int saveMineChiamate = 0;
  int fotoUrlChiamate = 0;
  String? ultimoNome;
  Uint8List? ultimaFoto;
  String? ultimaEstensione;

  @override
  Future<Profile?> getMine() async {
    if (attesaLettura != null) await attesaLettura!.future;
    if (erroreLettura != null) throw erroreLettura!;
    return profilo;
  }

  @override
  Future<Profile> saveMine({
    required String nome,
    Uint8List? foto,
    String? estensioneFoto,
  }) async {
    saveMineChiamate++;
    ultimoNome = nome;
    ultimaFoto = foto;
    ultimaEstensione = estensioneFoto;
    if (errore != null) throw errore!;
    final salvato = Profile(
      id: 'u1',
      nome: nome,
      fotoPath: foto == null ? null : 'u1/avatar.$estensioneFoto',
    );
    profilo = salvato;
    return salvato;
  }

  @override
  Future<String?> fotoUrl(String fotoPath) async {
    fotoUrlChiamate++;
    if (attesaFoto != null) await attesaFoto!.future;
    if (erroreFoto != null) throw erroreFoto!;
    return 'https://foto.test/$fotoPath';
  }
}

class FakeHomeRepository implements HomeRepository {
  FakeHomeRepository({this.casa, this.errore});

  Home? casa;
  Object? errore;
  Object? erroreLettura;
  Completer<void>? attesa;

  int getMineChiamate = 0;
  int createChiamate = 0;
  int joinChiamate = 0;
  String? ultimoNome;
  String? ultimoCodice;

  Future<void> _lavora() async {
    if (attesa != null) await attesa!.future;
    if (errore != null) throw errore!;
  }

  @override
  Future<Home?> getMine() async {
    getMineChiamate++;
    if (erroreLettura != null) throw erroreLettura!;
    return casa;
  }

  @override
  Future<Home> create(String nome) async {
    createChiamate++;
    ultimoNome = nome;
    await _lavora();
    final nuova = Home(id: 'h1', nome: nome, codiceInvito: 'ABCD2345');
    casa = nuova;
    return nuova;
  }

  @override
  Future<Home> join(String codice) async {
    joinChiamate++;
    ultimoCodice = codice;
    await _lavora();
    final trovata = Home(id: 'h1', nome: 'Casa Rossi', codiceInvito: codice);
    casa = trovata;
    return trovata;
  }
}

class FakeSpeseRepository implements SpeseRepository {
  FakeSpeseRepository({List<Spesa>? spese}) : spese = spese ?? [];

  /// Tutte le spese della casa, anche quelle pagate.
  final List<Spesa> spese;
  Object? errore;
  Object? erroreLettura;
  Completer<void>? attesa;

  int daPagareChiamate = 0;
  int creaChiamate = 0;
  int modificaChiamate = 0;
  int eliminaChiamate = 0;
  int segnaPagataChiamate = 0;
  int annullaPagataChiamate = 0;
  String? ultimaCasa;
  BozzaSpesa? ultimaBozza;
  bool? ultimoStimato;
  var _prossimoId = 100;

  Future<void> _lavora() async {
    if (attesa != null) await attesa!.future;
    if (errore != null) throw errore!;
  }

  Spesa _trova(String id) => spese.firstWhere((s) => s.id == id);

  void _sostituisci(Spesa nuova) {
    spese[spese.indexWhere((s) => s.id == nuova.id)] = nuova;
  }

  Spesa _da(
    String id,
    BozzaSpesa b, {
    bool stimato = false,
    DateTime? pagataIl,
    String? pagataDa,
  }) => Spesa(
    id: id,
    titolo: b.titolo.trim(),
    importo: b.importo,
    categoria: b.categoria,
    scadenza: b.scadenza,
    importoVariabile: b.importoVariabile,
    importoStimato: stimato,
    note: b.note,
    pagataIl: pagataIl,
    pagataDa: pagataDa,
    attivitaId: b.attivitaId,
  );

  @override
  Future<List<Spesa>> daPagare() async {
    daPagareChiamate++;
    if (attesa != null) await attesa!.future;
    if (erroreLettura != null) throw erroreLettura!;
    return spese.where((s) => !s.pagata).toList()
      ..sort((a, b) => a.scadenza.compareTo(b.scadenza));
  }

  @override
  Future<List<Spesa>> pagate() async {
    if (attesa != null) await attesa!.future;
    if (erroreLettura != null) throw erroreLettura!;
    return spese.where((s) => s.pagata).toList()
      ..sort((a, b) => b.pagataIl!.compareTo(a.pagataIl!));
  }

  @override
  Future<List<Spesa>> collegateA(String attivitaId) async {
    if (erroreLettura != null) throw erroreLettura!;
    return spese.where((s) => s.attivitaId == attivitaId).toList()
      ..sort((a, b) => a.scadenza.compareTo(b.scadenza));
  }

  @override
  Future<Spesa> crea(String homeId, BozzaSpesa bozza) async {
    creaChiamate++;
    ultimaCasa = homeId;
    ultimaBozza = bozza;
    await _lavora();
    final nuova = _da('s${_prossimoId++}', bozza);
    spese.add(nuova);
    return nuova;
  }

  @override
  Future<Spesa> modifica(
    String id,
    BozzaSpesa bozza, {
    required bool importoStimato,
  }) async {
    modificaChiamate++;
    ultimaBozza = bozza;
    ultimoStimato = importoStimato;
    await _lavora();
    final nuova = _da(id, bozza, stimato: importoStimato);
    _sostituisci(nuova);
    return nuova;
  }

  @override
  Future<void> elimina(String id) async {
    eliminaChiamate++;
    await _lavora();
    spese.removeWhere((s) => s.id == id);
  }

  @override
  Future<Spesa> segnaPagata(String id) async {
    segnaPagataChiamate++;
    await _lavora();
    final s = _trova(id);
    final pagata = _da(
      id,
      BozzaSpesa.da(s),
      stimato: s.importoStimato,
      pagataIl: DateTime(2026, 11, 26),
      pagataDa: 'u1',
    );
    _sostituisci(pagata);
    return pagata;
  }

  @override
  Future<Spesa> annullaPagata(String id) async {
    annullaPagataChiamate++;
    await _lavora();
    final s = _trova(id);
    final daPagare = _da(id, BozzaSpesa.da(s), stimato: s.importoStimato);
    _sostituisci(daPagare);
    return daPagare;
  }
}

/// I provider dell'app con i finti al posto di Supabase. Quelli non passati
/// partono vuoti; [altri] aggiunge override specifici del test.
List<Override> overrideDiProva({
  AuthRepository? auth,
  ProfileRepository? profiles,
  HomeRepository? homes,
  SpeseRepository? spese,
  AttivitaRepository? attivita,
  AllegatiRepository? allegati,
  SceglitoreFile? sceglitore,
  DateTime Function()? adesso,
  List<Override> altri = const [],
}) => [
  authRepositoryProvider.overrideWithValue(auth ?? FakeAuthRepository()),
  profileRepositoryProvider.overrideWithValue(
    profiles ?? FakeProfileRepository(),
  ),
  homeRepositoryProvider.overrideWithValue(homes ?? FakeHomeRepository()),
  speseRepositoryProvider.overrideWithValue(spese ?? FakeSpeseRepository()),
  attivitaRepositoryProvider.overrideWithValue(
    attivita ?? FakeAttivitaRepository([]),
  ),
  allegatiRepositoryProvider.overrideWith(
    (ref, homeId) => allegati ?? FakeAllegatiRepository(),
  ),
  sceglitoreFileProvider.overrideWithValue(sceglitore ?? FakeSceglitoreFile()),
  if (adesso != null) adessoProvider.overrideWithValue(adesso),
  ...altri,
];

/// Un contenitore Riverpod per i test, con [overrideDiProva]. Si chiude da
/// solo alla fine del test.
ProviderContainer contenitoreDiProva({
  AuthRepository? auth,
  ProfileRepository? profiles,
  HomeRepository? homes,
  SpeseRepository? spese,
  AttivitaRepository? attivita,
  AllegatiRepository? allegati,
  SceglitoreFile? sceglitore,
  DateTime Function()? adesso,
  List<Override> altri = const [],
}) => ProviderContainer.test(
  overrides: overrideDiProva(
    auth: auth,
    profiles: profiles,
    homes: homes,
    spese: spese,
    attivita: attivita,
    allegati: allegati,
    sceglitore: sceglitore,
    adesso: adesso,
    altri: altri,
  ),
);

/// Monta [child] usando i provider di [contenitore].
Widget conContenitore(ProviderContainer contenitore, Widget child) =>
    UncontrolledProviderScope(container: contenitore, child: child);

/// Una sessione vuota per costruire a mano un [OnboardingController].
SessioneCorrente sessioneDiProva([ProfileRepository? profiles]) =>
    contenitoreDiProva(profiles: profiles)
        .read(sessioneCorrenteProvider.notifier);

/// I provider con l'onboarding già "completato": Danila, Casa Rossi.
Future<ProviderContainer> casaCompletata({
  SpeseRepository? spese,
  AttivitaRepository? attivita,
  AllegatiRepository? allegati,
  SceglitoreFile? sceglitore,
  DateTime Function()? adesso,
}) async {
  final contenitore = contenitoreDiProva(
    auth: FakeAuthRepository(userId: 'u1'),
    profiles: FakeProfileRepository(
      profilo: const Profile(id: 'u1', nome: 'Danila'),
    ),
    homes: FakeHomeRepository(
      casa: const Home(id: 'h1', nome: 'Casa Rossi', codiceInvito: 'ABCD2345'),
    ),
    spese: spese,
    attivita: attivita,
    allegati: allegati,
    sceglitore: sceglitore,
    adesso: adesso,
  );
  await contenitore.read(onboardingControllerProvider).avvia();
  return contenitore;
}

/// Uno schermo da telefono (390×844), per i test di overflow: quello di
/// default dei test è largo 800 e nasconderebbe i problemi.
void comeUnTelefono(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Allegati in memoria: conta caricamenti, letture ed eliminazioni.
class FakeAllegatiRepository implements AllegatiRepository {
  final lista = <Allegato>[];
  int chiamateCarica = 0;
  int chiamateLettura = 0;
  List<String> ultimiPercorsiFirmati = [];
  int? fallisciAlla;
  Completer<void>? attesa;
  int chiamateElimina = 0;
  bool firmaFallisce = false;
  TipoProprietario? eliminaConTipo;
  String? eliminaConId;

  @override
  Future<List<Allegato>> di(TipoProprietario tipo, String id) async {
    chiamateLettura++;
    return List.of(lista);
  }

  @override
  Future<Allegato> carica(
    TipoProprietario tipo,
    String id,
    FileScelto file,
  ) async {
    chiamateCarica++;
    if (attesa != null) await attesa!.future;
    if (fallisciAlla == chiamateCarica) throw AppException.nessunaConnessione;
    final allegato = Allegato(
      id: 'a$chiamateCarica',
      path: 'h/a$chiamateCarica.pdf',
      nomeFile: file.nome,
      tipoMime: file.tipoMime,
      dimensione: file.byte.length,
      caricatoIl: DateTime(2026),
    );
    lista.add(allegato);
    return allegato;
  }

  @override
  Future<void> elimina(Allegato allegato) async {
    chiamateElimina++;
    lista.remove(allegato);
  }

  @override
  Future<void> eliminaCon(
    TipoProprietario tipo,
    String id,
    Future<void> Function() eliminaRiga,
  ) async {
    eliminaConTipo = tipo;
    eliminaConId = id;
    await eliminaRiga();
  }

  @override
  Future<Map<String, String>> urlFirmati(List<String> paths) async {
    ultimiPercorsiFirmati = paths;
    if (firmaFallisce) throw AppException.nessunaConnessione;
    return {for (final path in paths) path: 'https://foto.test/$path'};
  }
}

/// Attività in memoria, con errore e attesa configurabili.
class FakeAttivitaRepository implements AttivitaRepository {
  FakeAttivitaRepository(this.lista);
  final List<Attivita> lista;
  String? utenteId;
  Map<String, String> membri = {};
  Object? errore;
  Completer<void>? attesa;
  int salvaChiamate = 0;
  int aperteChiamate = 0;
  int segnaChiamate = 0;

  /// Come la RLS: una riservata la vedono l'assegnatario e chi l'ha creata.
  bool _visibile(Attivita a) =>
      !a.soloAssegnatario || a.assegnataA == utenteId || a.creataDa == utenteId;

  @override
  Future<List<Attivita>> aperte() async {
    aperteChiamate++;
    if (attesa != null) await attesa!.future;
    if (errore != null) throw errore!;
    return lista.where((a) => !a.fatta && _visibile(a)).toList();
  }

  @override
  Future<List<Attivita>> fatte() async =>
      lista.where((a) => a.fatta && _visibile(a)).toList();

  @override
  Future<Map<String, String>> nomiMembri() async => membri;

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
  }) async {
    salvaChiamate++;
    if (attesa != null) await attesa!.future;
    if (errore != null) throw errore!;
    final precedente = lista.where((a) => a.id == id).firstOrNull;
    final a = Attivita(
      id: id ?? 'nuova',
      titolo: titolo,
      descrizione: descrizione,
      scadenza: scadenza,
      assegnataA: assegnataA,
      soloAssegnatario: soloAssegnatario,
      priorita: priorita,
      inizioMinuti: inizioMinuti,
      fineMinuti: fineMinuti,
      fattaIl: precedente?.fattaIl,
      fattaDa: precedente?.fattaDa,
      creataDa: precedente == null ? utenteId : precedente.creataDa,
      creataIl: precedente?.creataIl ?? DateTime(2026, 11, 28),
    );
    lista.removeWhere((x) => x.id == a.id);
    lista.add(a);
    return (id: a.id, visibile: _visibile(a) ? a : null);
  }

  @override
  Future<Attivita> segnaFatta(String id, {required bool fatta}) async {
    segnaChiamate++;
    if (attesa != null) await attesa!.future;
    if (errore != null) throw errore!;
    final old = lista.firstWhere((a) => a.id == id);
    final next = Attivita(
      id: old.id,
      titolo: old.titolo,
      descrizione: old.descrizione,
      scadenza: old.scadenza,
      assegnataA: old.assegnataA,
      soloAssegnatario: old.soloAssegnatario,
      priorita: old.priorita,
      inizioMinuti: old.inizioMinuti,
      fineMinuti: old.fineMinuti,
      fattaIl: fatta ? DateTime(2026, 11, 28) : null,
      creataDa: old.creataDa,
      creataIl: old.creataIl,
    );
    lista[lista.indexOf(old)] = next;
    return next;
  }

  @override
  Future<void> elimina(String id) async {
    lista.removeWhere((a) => a.id == id);
  }
}

Attivita attivitaDiProva(
  String id,
  String titolo, {
  DateTime? scadenza,
  DateTime? creataIl,
}) => Attivita(
  id: id,
  titolo: titolo,
  scadenza: scadenza,
  creataIl: creataIl ?? DateTime(2026, 11, 28),
);

/// Sceglitore di file finto: restituisce [file] oppure lancia [errore].
class FakeSceglitoreFile implements SceglitoreFile {
  FakeSceglitoreFile({this.file, this.errore});

  FileScelto? file;
  Object? errore;
  final fontiChieste = <FonteAllegato>[];

  @override
  Future<FileScelto?> scegli(FonteAllegato fonte) async {
    fontiChieste.add(fonte);
    if (errore != null) throw errore!;
    return file;
  }
}
