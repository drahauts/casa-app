import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../ui/kit.dart';
import 'account_screen.dart';
import 'home_choice_screen.dart';
import 'name_screen.dart';
import 'onboarding_controller.dart';
import 'photo_screen.dart';
import 'recupero_password_screen.dart';
import 'welcome_screen.dart';
import 'widgets.dart';

/// I passi dell'onboarding (indirizzo `/onboarding`): mostra la schermata
/// del passo attuale. Quando l'onboarding è completato il router porta alla
/// Home, quindi qui non si arriva con `completato`.
class OnboardingPage extends StatelessWidget {
  const OnboardingPage({super.key, required this.controller});

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => switch (controller.step) {
        OnboardingStep.benvenuto => WelcomeScreen(
          onAccedi: controller.vaiAdAccount,
        ),
        OnboardingStep.account => AccountScreen.accesso(
          key: const ValueKey(OnboardingStep.account),
          controller: controller,
        ),
        OnboardingStep.registrazione => AccountScreen.registrazione(
          key: const ValueKey(OnboardingStep.registrazione),
          controller: controller,
        ),
        OnboardingStep.recupero => RecuperoPasswordScreen(
          key: const ValueKey(OnboardingStep.recupero),
          controller: controller,
          nuovaPassword: false,
        ),
        OnboardingStep.nuovaPassword => RecuperoPasswordScreen(
          key: const ValueKey(OnboardingStep.nuovaPassword),
          controller: controller,
          nuovaPassword: true,
        ),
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
        // Passi di passaggio: il router sta per cambiare indirizzo.
        OnboardingStep.caricamento ||
        OnboardingStep.completato => CaricamentoPage(controller: controller),
      },
    );
  }
}

/// Mentre si legge lo stato da Supabase (indirizzo `/avvio`).
/// Se fallisce, errore e "Riprova".
class CaricamentoPage extends StatelessWidget {
  const CaricamentoPage({super.key, required this.controller});

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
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
      },
    );
  }
}
