import 'dart:async';
import 'dart:typed_data';

import 'package:casa/auth/auth_repository.dart';
import 'package:casa/home/home.dart';
import 'package:casa/home/home_repository.dart';
import 'package:casa/profile/profile.dart';
import 'package:casa/profile/profile_repository.dart';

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
    userId = idDopoAccesso;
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
  }
}

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository({this.profilo, this.errore});

  Profile? profilo;
  Object? errore;
  Object? erroreLettura;

  int saveMineChiamate = 0;
  String? ultimoNome;
  Uint8List? ultimaFoto;
  String? ultimaEstensione;

  @override
  Future<Profile?> getMine() async {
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
  Future<String?> fotoUrl(String fotoPath) async =>
      'https://foto.test/$fotoPath';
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
