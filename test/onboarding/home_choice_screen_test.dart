import 'dart:async';

import 'package:casa/core/app_exception.dart';
import 'package:casa/onboarding/home_choice_screen.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/profile/profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  late FakeHomeRepository homes;
  late OnboardingController controller;

  setUp(() async {
    homes = FakeHomeRepository();
    controller = OnboardingController(
      auth: FakeAuthRepository(userId: 'u1'),
      profiles: FakeProfileRepository(
        profilo: const Profile(id: 'u1', nome: 'Danila'),
      ),
      homes: homes,
      sessione: sessioneDiProva(),
    );
    await controller.avvia();
  });

  Future<void> mostra(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(home: HomeChoiceScreen(controller: controller)),
  );

  final crea = find.byKey(const Key('casa-crea'));
  final entra = find.byKey(const Key('casa-entra'));

  Future<void> vaiAlCodice(WidgetTester tester) async {
    await tester.tap(find.text('Entra con un codice'));
    await tester.pumpAndSettle();
  }

  testWidgets('"Crea casa" con il nome vuoto mostra il messaggio', (
    tester,
  ) async {
    await mostra(tester);

    await tester.tap(crea);
    await tester.pump();

    expect(find.text('Inserisci il nome della casa'), findsOneWidget);
    expect(homes.createChiamate, 0);
  });

  testWidgets('con "Casa Rossi" chiama create("Casa Rossi")', (tester) async {
    await mostra(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome della casa'),
      ' Casa Rossi ',
    );
    await tester.tap(crea);
    await tester.pumpAndSettle();

    expect(homes.createChiamate, 1);
    expect(homes.ultimoNome, 'Casa Rossi');
  });

  testWidgets('il codice "abcd2345" viene inviato come join("ABCD2345")', (
    tester,
  ) async {
    await mostra(tester);
    await vaiAlCodice(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Codice'),
      'abcd2345',
    );
    await tester.tap(entra);
    await tester.pumpAndSettle();

    expect(homes.joinChiamate, 1);
    expect(homes.ultimoCodice, 'ABCD2345');
  });

  testWidgets(
    'un codice con lo 0 mostra "Codice non valido" senza chiamare join',
    (tester) async {
      await mostra(tester);
      await vaiAlCodice(tester);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Codice'),
        'ABCD0345',
      );
      await tester.tap(entra);
      await tester.pump();

      expect(find.text('Codice non valido'), findsOneWidget);
      expect(homes.joinChiamate, 0);
    },
  );

  testWidgets('un tocco doppio veloce su "Crea casa" fa una sola chiamata', (
    tester,
  ) async {
    homes.attesa = Completer<void>();
    await mostra(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nome della casa'),
      'Casa Rossi',
    );
    await tester.tap(crea);
    await tester.tap(crea, warnIfMissed: false);
    await tester.pump();

    expect(homes.createChiamate, 1);
    expect(tester.widget<FilledButton>(crea).onPressed, isNull);

    homes.attesa!.complete();
    await tester.pumpAndSettle();
  });

  testWidgets("mostra l'errore del controller", (tester) async {
    homes.errore = const AppException('Fai già parte di una casa');
    await mostra(tester);
    await vaiAlCodice(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Codice'),
      'ABCD2345',
    );
    await tester.tap(entra);
    await tester.pumpAndSettle();

    expect(find.text('Fai già parte di una casa'), findsOneWidget);
  });
}
