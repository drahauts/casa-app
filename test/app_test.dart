import 'package:casa/app.dart';
import 'package:casa/core/app_exception.dart';
import 'package:casa/home/home.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/profile/profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    late OnboardingController controller;

    setUp(() {
      auth = FakeAuthRepository();
      profiles = FakeProfileRepository();
      homes = FakeHomeRepository();
      controller = OnboardingController(
        auth: auth,
        profiles: profiles,
        homes: homes,
      );
    });

    Future<void> mostra(WidgetTester tester) async {
      await tester.pumpWidget(
        CasaApp(supabaseConfigured: true, controller: controller),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('prima di avvia mostra il caricamento', (tester) async {
      await tester.pumpWidget(
        CasaApp(supabaseConfigured: true, controller: controller),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('step=benvenuto mostra "Benvenuto in Casa"', (tester) async {
      await controller.avvia();
      await mostra(tester);

      expect(find.text('Benvenuto in Casa'), findsOneWidget);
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

    testWidgets('step=completato mostra nome, casa e codice', (tester) async {
      auth.userId = 'u1';
      profiles.profilo = const Profile(id: 'u1', nome: 'Danila');
      homes.casa = const Home(
        id: 'h1',
        nome: 'Casa Rossi',
        codiceInvito: 'ABCD2345',
      );
      await controller.avvia();
      await mostra(tester);

      expect(find.text('Ciao, Danila!'), findsOneWidget);
      expect(find.text('Casa: Casa Rossi'), findsOneWidget);
      expect(find.text('Codice invito: ABCD2345'), findsOneWidget);
    });

    testWidgets('"Copia" mette il codice negli appunti', (tester) async {
      String? copiato;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copiato = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      auth.userId = 'u1';
      profiles.profilo = const Profile(id: 'u1', nome: 'Danila');
      homes.casa = const Home(
        id: 'h1',
        nome: 'Casa Rossi',
        codiceInvito: 'ABCD2345',
      );
      await controller.avvia();
      await mostra(tester);

      await tester.tap(find.text('Copia'));
      await tester.pump();

      expect(copiato, 'ABCD2345');
      expect(find.text('Codice copiato'), findsOneWidget);
    });

    testWidgets('toccare "Esci" porta a "Benvenuto in Casa"', (tester) async {
      auth.userId = 'u1';
      profiles.profilo = const Profile(id: 'u1', nome: 'Danila');
      homes.casa = const Home(
        id: 'h1',
        nome: 'Casa Rossi',
        codiceInvito: 'ABCD2345',
      );
      await controller.avvia();
      await mostra(tester);

      await tester.tap(find.text('Esci'));
      await tester.pumpAndSettle();

      expect(find.text('Benvenuto in Casa'), findsOneWidget);
      expect(auth.signOutChiamate, 1);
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
