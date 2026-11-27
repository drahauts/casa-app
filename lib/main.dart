import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'auth/auth_repository.dart';
import 'config/supabase_config.dart';
import 'home/home_repository.dart';
import 'onboarding/onboarding_controller.dart';
import 'profile/profile_repository.dart';
import 'ui/formati.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await preparaFormati();

  OnboardingController? controller;
  if (SupabaseConfig.isConfigured) {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
    final client = Supabase.instance.client;
    controller = OnboardingController(
      auth: SupabaseAuthRepository(client),
      profiles: SupabaseProfileRepository(client),
      homes: SupabaseHomeRepository(client),
    );
    // Non si aspetta: intanto l'app mostra il caricamento.
    controller.avvia();
  }

  runApp(
    CasaApp(
      supabaseConfigured: SupabaseConfig.isConfigured,
      controller: controller,
    ),
  );
}
