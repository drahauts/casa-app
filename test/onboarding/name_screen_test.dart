import 'package:casa/onboarding/name_screen.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  late FakeProfileRepository profiles;
  late OnboardingController controller;

  setUp(() async {
    profiles = FakeProfileRepository();
    controller = OnboardingController(
      auth: FakeAuthRepository(userId: 'u1'),
      profiles: profiles,
      homes: FakeHomeRepository(),
      sessione: sessioneDiProva(),
    );
    await controller.avvia();
  });

  Future<void> mostra(WidgetTester tester) =>
      tester.pumpWidget(MaterialApp(home: NameScreen(controller: controller)));

  final campo = find.widgetWithText(TextFormField, 'Il tuo nome');

  testWidgets('con il nome vuoto compare "Inserisci il tuo nome"', (
    tester,
  ) async {
    await mostra(tester);

    await tester.tap(find.text('Avanti'));
    await tester.pump();

    expect(find.text('Inserisci il tuo nome'), findsOneWidget);
    expect(controller.step, OnboardingStep.nome);
  });

  testWidgets('con "  Danila " chiama impostaNome("Danila")', (tester) async {
    await mostra(tester);

    await tester.enterText(campo, '  Danila ');
    await tester.tap(find.text('Avanti'));
    await tester.pump();

    expect(controller.nomeInBozza, 'Danila');
    expect(controller.step, OnboardingStep.foto);
    expect(profiles.saveMineChiamate, 0);
  });

  testWidgets('il campo parte dal nome in bozza', (tester) async {
    controller.impostaNome('Danila');
    await mostra(tester);

    expect(find.text('Danila'), findsOneWidget);
  });
}
