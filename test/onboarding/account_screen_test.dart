import 'dart:async';

import 'package:casa/core/app_exception.dart';
import 'package:casa/onboarding/account_screen.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/onboarding/welcome_screen.dart';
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
    );
    await controller.avvia();
    controller.vaiAdAccount();
  });

  Future<void> mostra(WidgetTester tester) {
    return tester.pumpWidget(
      MaterialApp(home: AccountScreen(controller: controller)),
    );
  }

  Finder campo(String etichetta) =>
      find.widgetWithText(TextFormField, etichetta);
  final invia = find.byKey(const Key('account-invia'));

  testWidgets('WelcomeScreen mostra il titolo e "Inizia" chiama onInizia', (
    tester,
  ) async {
    var iniziato = false;
    await tester.pumpWidget(
      MaterialApp(home: WelcomeScreen(onInizia: () => iniziato = true)),
    );

    expect(find.text('Benvenuto in Casa'), findsOneWidget);
    await tester.tap(find.text('Inizia'));
    expect(iniziato, isTrue);
  });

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
    await mostra(tester);

    await tester.tap(find.text('Accedi'));
    await tester.pump();
    await tester.enterText(campo('Email'), 'danila@example.com');
    await tester.enterText(campo('Password'), 'password1');
    await tester.tap(invia);
    await tester.pump();

    expect(auth.signInChiamate, 1);
    expect(auth.signUpChiamate, 0);
  });

  testWidgets('la password è nascosta', (tester) async {
    await mostra(tester);

    final testo = tester.widget<TextField>(
      find.descendant(of: campo('Password'), matching: find.byType(TextField)),
    );
    expect(testo.obscureText, isTrue);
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
    expect(tester.widget<FilledButton>(invia).onPressed, isNull);

    auth.attesa!.complete();
    await tester.pumpAndSettle();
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
