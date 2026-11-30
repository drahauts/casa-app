import 'dart:async';

import 'package:casa/app.dart';
import 'package:casa/core/app_exception.dart';
import 'package:casa/home/home.dart';
import 'package:casa/impostazioni/impostazioni_page.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/profile/profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

Future<void> aspettaAnimazionePronta(WidgetTester tester) async {
  await tester.runAsync(() async {
    await rootBundle.load('assets/icon/casa_house.png');
  });
  final animazione = find.byWidgetPredicate(
    (widget) =>
        widget is Semantics &&
        widget.properties.label == 'Costruzione della casa',
  );
  for (var tentativo = 0; tentativo < 100; tentativo++) {
    await tester.pump();
    if (animazione.evaluate().isNotEmpty) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  fail('La casa non è comparsa entro 2 secondi.');
}

Finder semanticaSplash(String etichetta) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == etichetta,
);

void main() {
  testWidgets('CasaApp mostra il titolo Casa', (tester) async {
    await tester.pumpWidget(const CasaApp(supabaseConfigured: false));

    expect(find.text('Casa'), findsOneWidget);
  });

  testWidgets('senza configurazione mostra lo stato e non va in crash', (
    tester,
  ) async {
    await tester.pumpWidget(const CasaApp(supabaseConfigured: false));

    expect(find.text('Supabase non configurato'), findsOneWidget);
  });

  testWidgets('con configurazione mostra Supabase configurato', (tester) async {
    await tester.pumpWidget(const CasaApp(supabaseConfigured: true));

    expect(find.text('Supabase configurato ✅'), findsOneWidget);
  });

  group('con il controller dell\'onboarding', () {
    late FakeAuthRepository auth;
    late FakeProfileRepository profiles;
    late FakeHomeRepository homes;
    late FakeSpeseRepository spese;
    late OnboardingController controller;

    setUp(() {
      auth = FakeAuthRepository();
      profiles = FakeProfileRepository();
      homes = FakeHomeRepository();
      spese = FakeSpeseRepository();
      controller = OnboardingController(
        auth: auth,
        profiles: profiles,
        homes: homes,
      );
    });

    Future<void> mostra(WidgetTester tester) async {
      await tester.pumpWidget(
        CasaApp(
          supabaseConfigured: true,
          controller: controller,
          spese: spese,
          attivita: FakeAttivitaRepository([]),
          allegati: (_) => FakeAllegatiRepository(),
          adesso: () => DateTime(2026, 11, 26, 10),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('prima di avvia mostra il caricamento', (tester) async {
      await tester.pumpWidget(
        CasaApp(supabaseConfigured: true, controller: controller),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('step=benvenuto mostra "Benvenuto a Casa"', (tester) async {
      await controller.avvia();
      await mostra(tester);

      expect(find.text('Benvenuto a Casa'), findsOneWidget);
    });

    testWidgets('dal benvenuto si apre il login e si può cambiare schermata', (
      tester,
    ) async {
      await controller.avvia();
      await mostra(tester);

      await tester.tap(find.text('Accedi'));
      await tester.pumpAndSettle();

      expect(find.text('Bentornato!'), findsOneWidget);
      expect(find.byType(SegmentedButton), findsNothing);
      await tester.ensureVisible(find.text('Registrati'));
      await tester.tap(find.text('Registrati'));
      await tester.pumpAndSettle();
      expect(find.text('Crea account'), findsOneWidget);
      expect(find.text('Password dimenticata?'), findsNothing);
      await tester.ensureVisible(find.text('Accedi'));
      await tester.tap(find.text('Accedi'));
      await tester.pumpAndSettle();
      expect(find.text('Bentornato!'), findsOneWidget);
    });

    testWidgets('step=nome mostra la schermata del nome', (tester) async {
      auth.userId = 'u1';
      await controller.avvia();
      await mostra(tester);

      expect(find.text('Il tuo nome'), findsOneWidget);
    });

    testWidgets('il recupero riprende l’email del login e invia il link', (
      tester,
    ) async {
      await controller.avvia();
      controller.vaiAdAccount();
      await mostra(tester);
      final email = find.widgetWithText(TextFormField, 'Email');
      await tester.enterText(email, 'danila@example.com');
      await tester.ensureVisible(find.text('Password dimenticata?'));
      await tester.tap(find.text('Password dimenticata?'));
      await tester.pumpAndSettle();
      expect(find.text('Recupera la password'), findsOneWidget);
      expect(find.text('danila@example.com'), findsOneWidget);
      await tester.ensureVisible(find.text('Invia il link'));
      await tester.tap(find.text('Invia il link'));
      await tester.pumpAndSettle();
      expect(auth.emailRecupero, 'danila@example.com');
      expect(find.textContaining('Se l’indirizzo è associato'), findsOneWidget);
    });

    void completato() {
      auth.userId = 'u1';
      profiles.profilo = const Profile(id: 'u1', nome: 'Danila');
      homes.casa = const Home(
        id: 'h1',
        nome: 'Casa Rossi',
        codiceInvito: 'ABCD2345',
      );
    }

    testWidgets('step=completato mostra la Dashboard con il saluto', (
      tester,
    ) async {
      completato();
      await controller.avvia();
      await mostra(tester);

      expect(find.text('Danila 👋'), findsOneWidget);
      expect(spese.daPagareChiamate, 1);
    });

    testWidgets('dalle Impostazioni si vedono nome, casa e codice', (
      tester,
    ) async {
      completato();
      await controller.avvia();
      await mostra(tester);

      await tester.ensureVisible(find.text('Wallet'));
      await tester.tap(find.text('Wallet'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Impostazioni'));
      await tester.pumpAndSettle();

      expect(find.text('Danila'), findsOneWidget);
      expect(find.text('Casa Rossi'), findsOneWidget);
      expect(find.text('Codice invito: ABCD2345'), findsOneWidget);
    });

    testWidgets('"Esci" dalle Impostazioni porta a "Benvenuto a Casa"', (
      tester,
    ) async {
      completato();
      await controller.avvia();
      await mostra(tester);
      await tester.ensureVisible(find.text('Wallet'));
      await tester.tap(find.text('Wallet'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Impostazioni'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Esci'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Esci'));
      await tester.pumpAndSettle();

      expect(find.text('Benvenuto a Casa'), findsOneWidget);
      expect(find.byType(ImpostazioniPage), findsNothing);
      expect(auth.signOutChiamate, 1);
    });

    testWidgets("con un'altra casa si rileggono le sue spese", (tester) async {
      completato();
      await controller.avvia();
      await mostra(tester);
      await tester.ensureVisible(find.text('Wallet'));
      await tester.tap(find.text('Wallet'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Impostazioni'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Esci'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Esci'));
      await tester.pumpAndSettle();

      homes.casa = const Home(
        id: 'h2',
        nome: 'Casa Bianchi',
        codiceInvito: 'WXYZ6789',
      );
      await controller.accedi('altra@example.com', 'password');
      await tester.pumpAndSettle();

      expect(find.text('Danila 👋'), findsOneWidget);
      expect(spese.daPagareChiamate, 2);
    });

    testWidgets('se il caricamento fallisce mostra l\'errore e "Riprova"', (
      tester,
    ) async {
      auth.userId = 'u1';
      profiles.erroreLettura = AppException.nessunaConnessione;
      await controller.avvia();
      await mostra(tester);

      expect(find.text('Nessuna connessione'), findsOneWidget);

      profiles.erroreLettura = null;
      await tester.tap(find.text('Riprova'));
      await tester.pumpAndSettle();

      expect(find.text('Il tuo nome'), findsOneWidget);
    });
  });

  group('avvio animato', () {
    Future<CasaStartupData> datiBenvenuto() async {
      final controller = OnboardingController(
        auth: FakeAuthRepository(),
        profiles: FakeProfileRepository(),
        homes: FakeHomeRepository(),
      );
      await controller.avvia();
      return CasaStartupData(
        supabaseConfigured: true,
        controller: controller,
        spese: FakeSpeseRepository(),
        attivita: FakeAttivitaRepository([]),
        allegati: (_) => FakeAllegatiRepository(),
      );
    }

    Future<CasaStartupData> datiDashboard() async {
      final auth = FakeAuthRepository()..userId = 'u1';
      final profiles = FakeProfileRepository()
        ..profilo = const Profile(id: 'u1', nome: 'Danila');
      final homes = FakeHomeRepository()
        ..casa = const Home(
          id: 'h1',
          nome: 'Casa Rossi',
          codiceInvito: 'ABCD2345',
        );
      final controller = OnboardingController(
        auth: auth,
        profiles: profiles,
        homes: homes,
      );
      await controller.avvia();
      return CasaStartupData(
        supabaseConfigured: true,
        controller: controller,
        spese: FakeSpeseRepository(),
        attivita: FakeAttivitaRepository([]),
        allegati: (_) => FakeAllegatiRepository(),
      );
    }

    testWidgets('se l’app è pronta, aspetta la fine dell’animazione', (
      tester,
    ) async {
      final dati = await datiBenvenuto();

      await tester.pumpWidget(CasaApp.avvio(carica: () async => dati));
      await aspettaAnimazionePronta(tester);

      expect(find.text('Benvenuto a Casa'), findsNothing);
      expect(semanticaSplash('Costruzione della casa'), findsOneWidget);

      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();

      expect(find.text('Benvenuto a Casa'), findsOneWidget);
    });

    testWidgets('dopo l’animazione mantiene la casa finché l’app carica', (
      tester,
    ) async {
      final caricamento = Completer<CasaStartupData>();

      await tester.pumpWidget(CasaApp.avvio(carica: () => caricamento.future));
      await aspettaAnimazionePronta(tester);

      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      await tester.pump(const Duration(milliseconds: 200));

      expect(semanticaSplash('Casa costruita'), findsOneWidget);
      expect(semanticaSplash('Costruzione della casa'), findsNothing);
      expect(find.text('Benvenuto a Casa'), findsNothing);

      caricamento.complete(await datiBenvenuto());
      await tester.pump();
      await tester.pump();

      expect(find.text('Benvenuto a Casa'), findsOneWidget);
    });

    testWidgets('con animazioni ridotte non aspetta la sequenza', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final dati = await datiBenvenuto();

      await tester.pumpWidget(CasaApp.avvio(carica: () async => dati));
      await tester.pumpAndSettle();

      expect(find.text('Benvenuto a Casa'), findsOneWidget);
    });

    testWidgets('dopo la splash riapre la dashboard della casa salvata', (
      tester,
    ) async {
      final dati = await datiDashboard();

      await tester.pumpWidget(CasaApp.avvio(carica: () async => dati));
      await aspettaAnimazionePronta(tester);

      expect(find.text('Danila 👋'), findsNothing);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
      await tester.pumpAndSettle();

      expect(find.text('Danila 👋'), findsOneWidget);
    });
  });
}
