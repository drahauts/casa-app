import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/principale/schermata_principale.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../ui/aiuto.dart';

void main() {
  setUpAll(preparaFormati);

  late OnboardingController onboarding;
  late FakeSpeseRepository repo;

  setUp(() async {
    onboarding = await onboardingCompletato();
    repo = FakeSpeseRepository();
  });

  Future<void> mostra(WidgetTester tester, {double scala = 1.0}) async {
    await mostraNelKit(
      tester,
      SchermataPrincipale(
        onboarding: onboarding,
        repository: repo,
        adesso: () => DateTime(2026, 11, 26, 10),
      ),
      scala: scala,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tocca(WidgetTester tester, SchedaCasa scheda) async {
    await tester.tap(find.byKey(ValueKey(scheda)));
    await tester.pumpAndSettle();
  }

  testWidgets('si parte dalla Home con il saluto e si caricano le spese', (
    tester,
  ) async {
    await mostra(tester);

    expect(find.text('Bentornato,'), findsOneWidget);
    expect(find.text('Danila 👋'), findsOneWidget);
    expect(repo.daPagareChiamate, 1);
  });

  testWidgets('Attività e Storico sono "In arrivo"', (tester) async {
    await mostra(tester);

    await tocca(tester, SchedaCasa.attivita);
    expect(find.text('In arrivo'), findsOneWidget);
    expect(find.text('Bentornato,'), findsNothing);

    await tocca(tester, SchedaCasa.storico);
    expect(find.text('In arrivo'), findsOneWidget);

    await tocca(tester, SchedaCasa.home);
    expect(find.text('Bentornato,'), findsOneWidget);
  });

  testWidgets('la scheda Spese mostra le spese; una riga apre il modulo', (
    tester,
  ) async {
    repo.spese.add(
      Spesa(
        id: 's1',
        titolo: 'Bolletta luce',
        importo: 84,
        categoria: CategoriaSpesa.luce,
        scadenza: DateTime(2026, 11, 28),
      ),
    );
    await mostra(tester);

    await tocca(tester, SchedaCasa.spese);
    expect(find.text('Per mese'), findsOneWidget);

    await tester.tap(find.text('Bolletta luce'));
    await tester.pumpAndSettle();

    expect(find.text('Modifica spesa'), findsOneWidget);
  });

  testWidgets('+ → "Attività" apre la scheda Attività', (tester) async {
    await mostra(tester);

    await tester.tap(find.byTooltip('Aggiungi'));
    await tester.pumpAndSettle();
    expect(find.text('Cosa vuoi aggiungere?'), findsOneWidget);

    await tester.tap(find.text('Attività').last);
    await tester.pumpAndSettle();

    expect(find.text('Cosa vuoi aggiungere?'), findsNothing);
    expect(find.text('In arrivo'), findsOneWidget);
  });

  testWidgets('+ → "Spesa" apre il modulo della nuova spesa', (tester) async {
    await mostra(tester);

    await tester.tap(find.byTooltip('Aggiungi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spesa'));
    await tester.pumpAndSettle();

    expect(find.text('Nuova spesa'), findsOneWidget);
  });

  testWidgets('l\'ingranaggio apre le Impostazioni', (tester) async {
    await mostra(tester);

    await tester.tap(find.byTooltip('Impostazioni'));
    await tester.pumpAndSettle();

    expect(find.text('Codice invito: ABCD2345'), findsOneWidget);
  });

  testWidgets('a 1,5× non va in overflow', (tester) async {
    comeUnTelefono(tester);
    await mostra(tester, scala: 1.5);

    expect(tester.takeException(), isNull);
  });
}
