import 'dart:async';

import 'package:casa/auth/auth_repository.dart';
import 'package:casa/core/app_exception.dart';
import 'package:casa/onboarding/account_screen.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/onboarding/welcome_screen.dart';
import 'package:casa/ui/secondarie/indicatore_passi.dart';
import 'package:casa/ui/tema.dart';
import 'package:casa/ui/tokens.dart';
import 'package:casa/ui/base/pulsanti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  late FakeAuthRepository auth;
  late OnboardingController controller;

  setUp(() async {
    auth = FakeAuthRepository();
    controller = OnboardingController(
      auth: auth,
      profiles: FakeProfileRepository(),
      homes: FakeHomeRepository(),
      sessione: sessioneDiProva(),
    );
    await controller.avvia();
    controller.vaiAdAccount();
  });

  Future<void> mostra(WidgetTester tester, {bool registrazione = true}) {
    return tester.pumpWidget(
      MaterialApp(
        theme: temaChiaro,
        home: registrazione
            ? AccountScreen.registrazione(controller: controller)
            : AccountScreen.accesso(controller: controller),
      ),
    );
  }

  Finder campo(String etichetta) =>
      find.widgetWithText(TextFormField, etichetta);
  final invia = find.byKey(const Key('account-invia'));

  testWidgets('WelcomeScreen mostra la casa e "Accedi" apre il login', (
    tester,
  ) async {
    var loginAperto = false;
    await tester.pumpWidget(
      MaterialApp(home: WelcomeScreen(onAccedi: () => loginAperto = true)),
    );

    final illustrazione = tester.widget<Image>(find.byType(Image));
    expect(
      illustrazione.image,
      isA<AssetImage>().having(
        (immagine) => immagine.assetName,
        'assetName',
        'assets/icon/casa_house.png',
      ),
    );
    expect(
      tester.getSize(find.byType(Image)),
      const Size.square(Misure.illustrazioneAutenticazione),
    );
    expect(find.text('Benvenuto a Casa'), findsOneWidget);
    expect(find.text('Accedi'), findsOneWidget);
    expect(find.text('Inizia'), findsNothing);
    expect(
      find.text('Spese, attività e tranquillità, in un unico posto.'),
      findsOneWidget,
    );
    expect(find.byType(IndicatorePassi), findsNothing);
    await tester.tap(find.text('Accedi'));
    expect(loginAperto, isTrue);
  });

  testWidgets(
    'il benvenuto non va in overflow su schermo piccolo nei due temi',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      for (final tema in [temaChiaro, temaScuro]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: tema,
            home: WelcomeScreen(onAccedi: () {}),
          ),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('welcome-primary-button')), findsOneWidget);
      }
    },
  );

  testWidgets(
    'con email vuota "Registrati" mostra l\'errore e non chiama signUp',
    (tester) async {
      await mostra(tester);

      await tester.tap(invia);
      await tester.pump();

      expect(find.text("Inserisci un'email valida"), findsOneWidget);
      expect(auth.signUpChiamate, 0);
    },
  );

  testWidgets('con password corta mostra il messaggio della password', (
    tester,
  ) async {
    await mostra(tester);

    await tester.enterText(campo('Email'), 'danila@example.com');
    await tester.enterText(campo('Password'), '1234567');
    await tester.tap(invia);
    await tester.pump();

    expect(
      find.text('La password deve avere almeno 8 caratteri'),
      findsOneWidget,
    );
    expect(auth.signUpChiamate, 0);
  });

  testWidgets('con dati validi signUp viene chiamato una volta', (
    tester,
  ) async {
    await mostra(tester);

    expect(find.text('Registrati'), findsOneWidget);
    await tester.enterText(campo('Email'), 'danila@example.com');
    await tester.enterText(campo('Password'), 'password1');
    await tester.tap(invia);
    await tester.pump();

    expect(auth.signUpChiamate, 1);
    expect(auth.signInChiamate, 0);
  });

  testWidgets('in modalità "Accedi" il pulsante chiama signIn', (tester) async {
    await mostra(tester, registrazione: false);
    await tester.enterText(campo('Email'), 'danila@example.com');
    await tester.enterText(campo('Password'), 'breve');
    await tester.tap(invia);
    await tester.pump();

    expect(auth.signInChiamate, 1);
    expect(auth.signUpChiamate, 0);
  });

  testWidgets('la password si può mostrare e nascondere', (tester) async {
    await mostra(tester);

    final testo = find.descendant(
      of: campo('Password'),
      matching: find.byType(TextField),
    );
    expect(tester.widget<TextField>(testo).obscureText, isTrue);
    await tester.tap(find.byTooltip('Mostra password'));
    await tester.pump();
    expect(tester.widget<TextField>(testo).obscureText, isFalse);
    await tester.tap(find.byTooltip('Nascondi password'));
    await tester.pump();
    expect(tester.widget<TextField>(testo).obscureText, isTrue);
  });

  testWidgets(
    'gli errori dei campi possono andare su due righe (schermi stretti)',
    (tester) async {
      await mostra(tester);

      for (final etichetta in ['Email', 'Password']) {
        final testo = tester.widget<TextField>(
          find.descendant(
            of: campo(etichetta),
            matching: find.byType(TextField),
          ),
        );
        expect(testo.decoration?.errorMaxLines, 2, reason: etichetta);
      }
    },
  );

  testWidgets('con occupato il pulsante è disabilitato', (tester) async {
    auth.attesa = Completer<void>();
    await mostra(tester);

    await tester.enterText(campo('Email'), 'danila@example.com');
    await tester.enterText(campo('Password'), 'password1');
    await tester.tap(invia);
    await tester.pump();

    expect(controller.occupato, isTrue);
    expect(tester.widget<PulsantePrimario>(invia).onPressed, isNull);

    auth.attesa!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets('il pulsante Apple è accessibile e avvia il provider Apple', (
    tester,
  ) async {
    auth.esitoSocial = EsitoSocial.annullato;
    await mostra(tester, registrazione: false);
    final apple = find.byTooltip('Continua con Apple');
    await tester.ensureVisible(apple);
    await tester.tap(apple);
    await tester.pumpAndSettle();
    expect(auth.ultimoProvider, ProviderSocial.apple);
    expect(controller.step, OnboardingStep.account);
    expect(controller.errore, isNull);
  });

  testWidgets('con tastiera aperta il form resta scorrevole', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.view.viewInsets = const FakeViewPadding(bottom: 290);
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await mostra(tester, registrazione: false);
    await tester.ensureVisible(campo('Password'));
    await tester.enterText(campo('Password'), 'password1');
    await tester.pump();
    await tester.ensureVisible(invia);
    expect(tester.takeException(), isNull);
    expect(tester.getRect(invia).bottom, lessThanOrEqualTo(278));
  });

  testWidgets("con un errore nel controller il testo dell'errore è visibile", (
    tester,
  ) async {
    auth.errore = const AppException('Email o password non corretti');
    await mostra(tester);

    await tester.enterText(campo('Email'), 'danila@example.com');
    await tester.enterText(campo('Password'), 'password1');
    await tester.tap(invia);
    await tester.pumpAndSettle();

    expect(find.text('Email o password non corretti'), findsOneWidget);
  });
}
