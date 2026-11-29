import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'allegati/allegati_repository.dart';
import 'app.dart';
import 'attivita/attivita_repository.dart';
import 'auth/auth_repository.dart';
import 'avvio/precaricamento_casa.dart';
import 'config/supabase_config.dart';
import 'home/home_repository.dart';
import 'onboarding/onboarding_controller.dart';
import 'profile/profile_repository.dart';
import 'spese/spese_repository.dart';
import 'ui/formati.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(CasaApp.avvio(carica: _caricaCasa));
}

Future<CasaStartupData> _caricaCasa() async {
  await preparaFormati();

  if (!SupabaseConfig.isConfigured) {
    return const CasaStartupData(supabaseConfigured: false);
  }

  await Supabase.initialize(
    url: SupabaseConfig.url,
    publishableKey: SupabaseConfig.publishableKey,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
      detectSessionInUriPredicate: SupabaseAuthRepository.callbackSdkConsentito,
    ),
  );
  final client = Supabase.instance.client;
  final controller = OnboardingController(
    auth: SupabaseAuthRepository(client, await SharedPreferences.getInstance()),
    profiles: SupabaseProfileRepository(client),
    homes: SupabaseHomeRepository(client),
  );
  final spese = SupabaseSpeseRepository(client);
  final attivita = SupabaseAttivitaRepository(client);
  AllegatiRepository allegatiPerCasa(String homeId) =>
      SupabaseAllegatiRepository(client, homeId: homeId);
  final datiCasaPrecaricati = await PrecaricamentoCasa(
    onboarding: controller,
    spese: spese,
    attivita: attivita,
    allegati: allegatiPerCasa,
  ).carica();

  return CasaStartupData(
    supabaseConfigured: true,
    controller: controller,
    spese: spese,
    attivita: attivita,
    allegati: allegatiPerCasa,
    datiCasaPrecaricati: datiCasaPrecaricati,
  );
}
