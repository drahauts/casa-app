import 'package:casa/app.dart';
import 'package:casa/home/home.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/profile/profile.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

/// Le schermate della fase 2 usano i pezzi del kit (spec del kit §11).
void main() {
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

  /// Porta il controller al passo voluto, con i fake.
  Future<void> vaiA(OnboardingStep passo) async {
    switch (passo) {
      case OnboardingStep.benvenuto:
        await controller.avvia();
      case OnboardingStep.account:
        await controller.avvia();
        controller.vaiAdAccount();
      case OnboardingStep.registrazione:
        await controller.avvia();
        controller.vaiARegistrazione();
      case OnboardingStep.recupero:
        await controller.avvia();
        controller.vaiARecupero('');
      case OnboardingStep.nuovaPassword:
        auth.userId = 'u1';
        auth.recuperoInCorso = true;
        await controller.avvia();
      case OnboardingStep.nome:
        auth.userId = 'u1';
        await controller.avvia();
      case OnboardingStep.foto:
        auth.userId = 'u1';
        await controller.avvia();
        controller.impostaNome('Danila');
      case OnboardingStep.casa:
        auth.userId = 'u1';
        profiles.profilo = const Profile(id: 'u1', nome: 'Danila');
        await controller.avvia();
      case OnboardingStep.completato:
        auth.userId = 'u1';
        profiles.profilo = const Profile(id: 'u1', nome: 'Danila');
        homes.casa = const Home(
          id: 'h1',
          nome: 'Casa Rossi',
          codiceInvito: 'ABCD2345',
        );
        await controller.avvia();
      case OnboardingStep.caricamento:
        break;
    }
    expect(controller.step, passo);
  }

  Future<void> mostra(
    WidgetTester tester, {
    Brightness luminosita = Brightness.dark,
    double scala = 1.0,
  }) async {
    tester.platformDispatcher.platformBrightnessTestValue = luminosita;
    tester.platformDispatcher.textScaleFactorTestValue = scala;
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      CasaApp(
        supabaseConfigured: true,
        controller: controller,
        spese: FakeSpeseRepository(),
        attivita: FakeAttivitaRepository([]),
        allegati: (_) => FakeAllegatiRepository(),
      ),
    );
    await tester.pumpAndSettle();
  }

  const passiConSfondo = [
    OnboardingStep.benvenuto,
    OnboardingStep.account,
    OnboardingStep.registrazione,
    OnboardingStep.recupero,
    OnboardingStep.nuovaPassword,
    OnboardingStep.nome,
    OnboardingStep.foto,
    OnboardingStep.casa,
    OnboardingStep.completato,
  ];

  for (final passo in passiConSfondo) {
    testWidgets('${passo.name}: ha SfondoCasa', (tester) async {
      await vaiA(passo);
      await mostra(tester);
      expect(find.byType(SfondoCasa), findsOneWidget);
    });
  }

  const numeroDelPasso = {
    OnboardingStep.nome: 1,
    OnboardingStep.foto: 2,
    OnboardingStep.casa: 3,
  };

  for (final MapEntry(key: passo, value: numero) in numeroDelPasso.entries) {
    testWidgets('${passo.name}: si legge "Passo $numero di 3"', (tester) async {
      await vaiA(passo);
      await mostra(tester);
      expect(find.bySemanticsLabel('Passo $numero di 3'), findsOneWidget);
    });
  }

  testWidgets('il titolo della schermata è un\'intestazione', (tester) async {
    await vaiA(OnboardingStep.nome);
    await mostra(tester);
    expect(
      tester.getSemantics(find.text('Come ti chiami?')),
      isSemantics(label: 'Come ti chiami?', isHeader: true),
    );
  });

  testWidgets('il benvenuto mostra il titolo senza indicatore dei passi', (
    tester,
  ) async {
    await vaiA(OnboardingStep.benvenuto);
    await mostra(tester);
    expect(find.byType(IndicatorePassi), findsNothing);
    expect(find.text('Benvenuto a Casa'), findsOneWidget);
  });

  testWidgets('la foto mostra l\'iniziale del nome in bozza', (tester) async {
    await vaiA(OnboardingStep.foto);
    await mostra(tester);
    expect(find.byType(AvatarCasa), findsOneWidget);
    expect(find.text('D'), findsOneWidget);
  });

  testWidgets('le Impostazioni usano AvatarCasa e CardCodiceInvito', (
    tester,
  ) async {
    await vaiA(OnboardingStep.completato);
    await mostra(tester);
    await tester.ensureVisible(find.text('Wallet'));
    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Impostazioni'));
    await tester.pumpAndSettle();
    expect(find.byType(AvatarCasa), findsOneWidget);
    expect(find.byType(CardCodiceInvito), findsOneWidget);
    expect(find.text('Rigenera'), findsNothing);
  });

  testWidgets('il messaggio d\'errore usa erroreTesto', (tester) async {
    await vaiA(OnboardingStep.casa);
    homes.errore = Exception('rete');
    await controller.creaCasa('Casa Rossi');
    await mostra(tester);
    final errore = tester.widget<Text>(
      find.text('Qualcosa è andato storto, riprova'),
    );
    expect(errore.style!.color, CasaColori.scuro.erroreTesto);
  });

  for (final luminosita in Brightness.values) {
    for (final passo in passiConSfondo) {
      testWidgets(
        '${passo.name} a 1,5× (${luminosita.name}): niente overflow',
        (tester) async {
          await vaiA(passo);
          await mostra(tester, luminosita: luminosita, scala: 1.5);
          expect(tester.takeException(), isNull);
          if (passo == OnboardingStep.account ||
              passo == OnboardingStep.registrazione) {
            expect(find.byType(IndicatorePassi), findsNothing);
          }
        },
      );
    }
  }
}
