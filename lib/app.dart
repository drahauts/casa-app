import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:image_picker/image_picker.dart';

import 'onboarding/account_screen.dart';
import 'onboarding/home_choice_screen.dart';
import 'onboarding/name_screen.dart';
import 'onboarding/onboarding_controller.dart';
import 'onboarding/photo_screen.dart';
import 'onboarding/welcome_screen.dart';
import 'onboarding/widgets.dart';
import 'principale/schermata_principale.dart';
import 'allegati/allegati_repository.dart';
import 'attivita/attivita_repository.dart';
import 'spese/spese_repository.dart';
import 'ui/kit.dart';

class CasaApp extends StatelessWidget {
  const CasaApp({
    super.key,
    required this.supabaseConfigured,
    this.controller,
    this.spese,
    this.attivita,
    this.allegati,
    this.adesso = DateTime.now,
  });

  final bool supabaseConfigured;

  /// Null quando Supabase non è configurato (non c'è niente da collegare).
  final OnboardingController? controller;

  /// Le spese della casa: serve dopo l'onboarding (passo `completato`).
  final SpeseRepository? spese;

  /// Le attività della casa (come [spese]).
  final AttivitaRepository? attivita;

  /// Gli allegati: si creano quando si conosce la casa (servono i percorsi
  /// `<id della casa>/…` del bucket).
  final AllegatiRepository Function(String homeId)? allegati;

  /// L'orologio: nei test si usa una data fissa.
  final DateTime Function() adesso;

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    return MaterialApp(
      title: 'Casa',
      theme: temaChiaro,
      darkTheme: temaScuro,
      themeMode: ThemeMode.system,
      locale: const Locale('it', 'IT'),
      supportedLocales: const [Locale('it', 'IT')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => CorniceCasa(child: child!),
      home: !supabaseConfigured || controller == null
          ? _StatoConfigurazione(supabaseConfigured: supabaseConfigured)
          : ListenableBuilder(
              listenable: controller,
              builder: (context, _) => _schermata(controller),
            ),
    );
  }

  /// La schermata del passo corrente.
  Widget _schermata(OnboardingController controller) {
    return switch (controller.step) {
      OnboardingStep.caricamento => _Caricamento(controller: controller),
      OnboardingStep.benvenuto => WelcomeScreen(
        onInizia: controller.vaiAdAccount,
      ),
      OnboardingStep.account => AccountScreen(controller: controller),
      OnboardingStep.nome => NameScreen(controller: controller),
      OnboardingStep.foto => PhotoScreen(
        controller: controller,
        scegliFoto: () => ImagePicker().pickImage(
          source: ImageSource.gallery,
          maxWidth: 512,
          imageQuality: 80,
        ),
      ),
      OnboardingStep.casa => HomeChoiceScreen(controller: controller),
      // La chiave cambia con la casa: dopo "Esci" e un altro accesso si
      // crea un nuovo controller delle spese, senza quelle della casa di prima.
      OnboardingStep.completato => SchermataPrincipale(
        key: ValueKey(controller.casa?.id),
        onboarding: controller,
        repository: spese!,
        attivita: attivita!,
        allegati: allegati!(controller.casa!.id),
        adesso: adesso,
      ),
    };
  }
}

/// Mentre si legge lo stato da Supabase. Se fallisce, errore e "Riprova".
class _Caricamento extends StatelessWidget {
  const _Caricamento({required this.controller});

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    final errore = controller.errore;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SfondoCasa(
        child: Center(
          child: errore == null || controller.occupato
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(Spazi.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MessaggioErrore(errore),
                      const SizedBox(height: Spazi.l),
                      FilledButton(
                        onPressed: controller.avvia,
                        child: const Text('Riprova'),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

/// La schermata della Fase 1: dice se Supabase è configurato.
class _StatoConfigurazione extends StatelessWidget {
  const _StatoConfigurazione({required this.supabaseConfigured});

  final bool supabaseConfigured;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Casa')),
      extendBodyBehindAppBar: true,
      body: SfondoCasa(
        child: Center(
          child: Text(
            supabaseConfigured
                ? 'Supabase configurato ✅'
                : 'Supabase non configurato',
          ),
        ),
      ),
    );
  }
}
