import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../allegati/allegati_repository.dart';
import '../attivita/attivita_controller.dart';
import '../attivita/attivita_repository.dart';
import '../onboarding/onboarding_controller.dart';
import '../sessione/sessione.dart';
import '../spese/spese_controller.dart';
import '../spese/spese_repository.dart';

part 'precaricamento_casa.g.dart';

/// I controller della casa che l'avvio ha già caricato per la Home.
/// L'ID evita di riusare queste liste se l'utente esce e accede a un'altra casa.
class DatiCasaPrecaricati {
  DatiCasaPrecaricati({
    required this.homeId,
    required this.sessione,
    required this.spese,
    required this.attivita,
  });

  final String homeId;
  final int sessione;
  final SpeseController spese;
  final AttivitaController attivita;

  var _spesePrese = false;
  var _attivitaPrese = false;

  /// Valgono solo per la stessa sessione e la stessa Casa attiva (P7).
  bool valgonoPer(Sessione attuale) =>
      attuale.numero == sessione && attuale.casaAttiva?.id == homeId;

  /// Lo [SpeseController] precaricato per la Casa [casa], se vale ancora.
  /// Si consegna una volta sola: chi lo prende lo chiude quando ha finito.
  SpeseController? prendiSpese(String casa, Sessione attuale) {
    if (_spesePrese || casa != homeId || !valgonoPer(attuale)) return null;
    _spesePrese = true;
    return spese;
  }

  /// Come [prendiSpese], per l'[AttivitaController].
  AttivitaController? prendiAttivita(String casa, Sessione attuale) {
    if (_attivitaPrese || casa != homeId || !valgonoPer(attuale)) return null;
    _attivitaPrese = true;
    return attivita;
  }
}

/// I dati precaricati dall'avvio, finché non cambia la sessione: dopo
/// un'uscita o un nuovo accesso non restano liste della Casa precedente.
@Riverpod(keepAlive: true)
class Precaricati extends _$Precaricati {
  @override
  DatiCasaPrecaricati? build() {
    ref.listen(sessioneCorrenteProvider.select((s) => s.numero), (_, _) {
      state = null;
    });
    return null;
  }

  void imposta(DatiCasaPrecaricati? dati) => state = dati;
}

/// Coordina il caricamento iniziale dopo il ripristino della sessione.
class PrecaricamentoCasa {
  const PrecaricamentoCasa({
    required this.onboarding,
    required this.sessione,
    required this.spese,
    required this.attivita,
    required this.allegati,
    this.adesso = DateTime.now,
  });

  final OnboardingController onboarding;
  final SessioneCorrente sessione;
  final SpeseRepository spese;
  final AttivitaRepository attivita;
  final AllegatiRepository Function(String homeId) allegati;
  final DateTime Function() adesso;

  Future<DatiCasaPrecaricati?> carica() async {
    if (onboarding.step == OnboardingStep.caricamento) {
      await onboarding.avvia();
    }

    final casa = sessione.attuale.casaAttiva;
    if (onboarding.step != OnboardingStep.completato || casa == null) {
      return null;
    }

    final speseHome = SpeseController(
      repository: spese,
      homeId: casa.id,
      adesso: adesso,
    );
    final attivitaHome = AttivitaController(
      repository: attivita,
      allegati: allegati(casa.id),
    );

    // L'avatar è utile, ma non deve trattenere la schermata di avvio.
    unawaited(sessione.precaricaFotoProfilo());

    // I controller trasformano gli errori in stato visibile alla Home.
    // Le due letture sono indipendenti e possono procedere insieme.
    await Future.wait([speseHome.carica(), attivitaHome.carica()]);

    return DatiCasaPrecaricati(
      homeId: casa.id,
      sessione: sessione.attuale.numero,
      spese: speseHome,
      attivita: attivitaHome,
    );
  }
}
