import 'package:casa/impostazioni/impostazioni_page.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../ui/aiuto.dart';

void main() {
  late OnboardingController controller;

  setUp(() async {
    controller = await onboardingCompletato();
  });

  Future<void> mostra(
    WidgetTester tester, {
    double scala = 1.0,
    Brightness luminosita = Brightness.dark,
  }) async {
    await mostraNelKit(
      tester,
      ImpostazioniPage(controller: controller),
      scala: scala,
      luminosita: luminosita,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('mostra nome, casa e codice di invito', (tester) async {
    await mostra(tester);

    expect(find.text('Impostazioni'), findsOneWidget);
    expect(find.text('Danila'), findsOneWidget);
    expect(find.text('Casa Rossi'), findsOneWidget);
    expect(find.text('Codice invito: ABCD2345'), findsOneWidget);
    expect(find.text('Esci'), findsOneWidget);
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
    await mostra(tester);

    await tester.tap(find.text('Copia'));
    await tester.pump();

    expect(copiato, 'ABCD2345');
    expect(find.text('Codice copiato'), findsOneWidget);
  });

  for (final luminosita in Brightness.values) {
    testWidgets('a 1,5× non va in overflow ($luminosita)', (tester) async {
      comeUnTelefono(tester);
      await mostra(tester, scala: 1.5, luminosita: luminosita);

      expect(tester.takeException(), isNull);
    });
  }
}
