import 'package:casa/app.dart';
import 'package:casa/core/app_exception.dart';
import 'package:casa/home/home.dart';
import 'package:casa/impostazioni/impostazioni_page.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/profile/profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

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

    testWidgets('"Inizia" porta alla schermata dell\'account', (tester) async {
      await controller.avvia();
      await mostra(tester);

      await tester.tap(find.text('Inizia'));
      await tester.pumpAndSettle();

      expect(find.text('Registrati'), findsOneWidget);
    });

    testWidgets('step=nome mostra la schermata del nome', (tester) async {
      auth.userId = 'u1';
      await controller.avvia();
      await mostra(tester);

      expect(find.text('Il tuo nome'), findsOneWidget);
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
      await tester.tap(find.byTooltip('Impostazioni'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Esci'));
      await tester.pumpAndSettle();

      expect(find.text('Benvenuto a Casa'), findsOneWidget);
      expect(find.byType(ImpostazioniPage), findsNothing);
      expect(auth.signOutChiamate, 1);
    });

    testWidgets("con un'altra casa si rileggono le sue spese", (tester) async {
      completato();
      await controller.avvia();
      await mostra(tester);
      await tester.tap(find.byTooltip('Impostazioni'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Esci'));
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
}
