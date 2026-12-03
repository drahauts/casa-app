import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'allegati/allegati_repository.dart';
import 'app.dart';
import 'attivita/attivita_repository.dart';
import 'auth/auth_repository.dart';
import 'avvio/precaricamento_casa.dart';
import 'config/supabase_config.dart';
import 'core/orologio.dart';
import 'core/preferenze.dart';
import 'onboarding/onboarding_controller.dart';
import 'sessione/sessione.dart';
import 'spese/spese_repository.dart';
import 'ui/formati.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // ProviderScope: il contenitore di tutti i provider dell'app (Riverpod).
  runApp(ProviderScope(child: CasaApp.avvio(carica: _caricaCasa)));
}

Future<CasaStartupData> _caricaCasa(ProviderContainer contenitore) async {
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
  // L'accesso salvato si legge dalle preferenze: devono essere pronte.
  await contenitore.read(preferenzeProvider.future);

  final datiCasaPrecaricati = await PrecaricamentoCasa(
    onboarding: contenitore.read(onboardingControllerProvider),
    sessione: contenitore.read(sessioneCorrenteProvider.notifier),
    spese: contenitore.read(speseRepositoryProvider),
    attivita: contenitore.read(attivitaRepositoryProvider),
    allegati: (homeId) => contenitore.read(allegatiRepositoryProvider(homeId)),
    adesso: contenitore.read(adessoProvider),
  ).carica();
  contenitore.read(precaricatiProvider.notifier).imposta(datiCasaPrecaricati);

  return const CasaStartupData(supabaseConfigured: true);
}
