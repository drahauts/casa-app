import 'dart:async';

import '../allegati/allegati_repository.dart';
import '../attivita/attivita_controller.dart';
import '../attivita/attivita_repository.dart';
import '../onboarding/onboarding_controller.dart';
import '../spese/spese_controller.dart';
import '../spese/spese_repository.dart';

/// I controller della casa che l'avvio ha già caricato per la Home.
/// L'ID evita di riusare queste liste se l'utente esce e accede a un'altra casa.
class DatiCasaPrecaricati {
  const DatiCasaPrecaricati({
    required this.homeId,
    required this.sessione,
    required this.spese,
    required this.attivita,
  });

  final String homeId;
  final int sessione;
  final SpeseController spese;
  final AttivitaController attivita;
}

/// Coordina il caricamento iniziale dopo il ripristino della sessione.
class PrecaricamentoCasa {
  const PrecaricamentoCasa({
    required this.onboarding,
    required this.spese,
    required this.attivita,
    required this.allegati,
    this.adesso = DateTime.now,
  });

  final OnboardingController onboarding;
  final SpeseRepository spese;
  final AttivitaRepository attivita;
  final AllegatiRepository Function(String homeId) allegati;
  final DateTime Function() adesso;

  Future<DatiCasaPrecaricati?> carica() async {
    if (onboarding.step == OnboardingStep.caricamento) {
      await onboarding.avvia();
    }

    final casa = onboarding.casa;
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
    unawaited(onboarding.precaricaFotoProfilo());

    // I controller trasformano gli errori in stato visibile alla Home.
    // Le due letture sono indipendenti e possono procedere insieme.
    await Future.wait([speseHome.carica(), attivitaHome.carica()]);

    return DatiCasaPrecaricati(
      homeId: casa.id,
      sessione: onboarding.sessione,
      spese: speseHome,
      attivita: attivitaHome,
    );
  }
}
