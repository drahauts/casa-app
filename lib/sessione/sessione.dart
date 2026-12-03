import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../home/home.dart';
import '../profile/profile.dart';
import '../profile/profile_repository.dart';

part 'sessione.g.dart';

/// Chi sta usando l'app e in quale Casa (A6).
///
/// [numero] cambia a ogni accesso e uscita: ciò che appartiene a una sessione
/// (pagine, dati precaricati) lo usa per non sopravvivere alla successiva.
/// [casaAttiva] è la Casa in cui si lavora: non si assume che la persona ne
/// abbia una sola (P3).
@immutable
class Sessione {
  const Sessione({this.numero = 0, this.profilo, this.casaAttiva});

  final int numero;
  final Profile? profilo;
  final Home? casaAttiva;

  @override
  bool operator ==(Object other) =>
      other is Sessione &&
      other.numero == numero &&
      other.profilo == profilo &&
      other.casaAttiva == casaAttiva;

  @override
  int get hashCode => Object.hash(numero, profilo, casaAttiva);
}

/// Il servizio della sessione: lo aggiorna l'onboarding mentre fa i suoi
/// passi; Home, Wallet e Profilo lo leggono.
@Riverpod(keepAlive: true)
class SessioneCorrente extends _$SessioneCorrente {
  final Map<String, ({String url, DateTime scadeIl})> _fotoUrlCache = {};
  final Map<String, Future<String?>> _fotoUrlInCorso = {};

  @override
  Sessione build() => const Sessione();

  /// Lo stato attuale, per chi non è un widget (per esempio l'onboarding).
  Sessione get attuale => state;

  /// Un nuovo accesso o un'uscita: si dimentica tutto della sessione prima.
  void nuova() {
    _svuotaFoto();
    state = Sessione(numero: state.numero + 1);
  }

  /// Il profilo dell'utente corrente; null se non l'ha ancora creato.
  void impostaProfilo(Profile? profilo) {
    if (state.profilo?.fotoPath != profilo?.fotoPath) _svuotaFoto();
    state = Sessione(
      numero: state.numero,
      profilo: profilo,
      casaAttiva: state.casaAttiva,
    );
  }

  /// La Casa in cui si lavora; null se non ce n'è ancora una.
  void impostaCasaAttiva(Home? casa) {
    state = Sessione(
      numero: state.numero,
      profilo: state.profilo,
      casaAttiva: casa,
    );
  }

  /// Toglie profilo e Casa senza cambiare sessione (per esempio l'account
  /// è nuovo, o l'utente non è più riconosciuto).
  void svuota() {
    _svuotaFoto();
    state = Sessione(numero: state.numero);
  }

  void _svuotaFoto() {
    _fotoUrlCache.clear();
    _fotoUrlInCorso.clear();
  }

  /// L'URL firmato della foto del profilo, riusato per 55 minuti.
  Future<String?> fotoUrl(String fotoPath) {
    final urlInCache = _fotoUrlCache[fotoPath];
    if (urlInCache != null && DateTime.now().isBefore(urlInCache.scadeIl)) {
      return Future.value(urlInCache.url);
    }
    if (urlInCache != null) _fotoUrlCache.remove(fotoPath);
    final profili = ref.read(profileRepositoryProvider);
    return _fotoUrlInCorso.putIfAbsent(fotoPath, () async {
      try {
        final url = await profili
            .fotoUrl(fotoPath)
            .timeout(const Duration(seconds: 4));
        if (url != null) {
          _fotoUrlCache[fotoPath] = (
            url: url,
            scadeIl: DateTime.now().add(const Duration(minutes: 55)),
          );
        }
        return url;
      } catch (_) {
        return null;
      } finally {
        _fotoUrlInCorso.remove(fotoPath);
      }
    });
  }

  /// Prepara l'URL della foto, così la Home la mostra subito.
  Future<void> precaricaFotoProfilo() async {
    final percorso = state.profilo?.fotoPath;
    if (percorso != null) await fotoUrl(percorso);
  }
}
