import 'package:casa/impostazioni/impostazioni_page.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../ui/aiuto.dart';

void main() {
  late ProviderContainer contenitore;
  late OnboardingController controller;

  setUp(() async {
    contenitore = await casaCompletata();
    controller = contenitore.read(onboardingControllerProvider);
  });

  Future<void> mostra(
    WidgetTester tester, {
    double scala = 1.0,
    Brightness luminosita = Brightness.dark,
  }) async {
    await mostraNelKit(
      tester,
      const SizedBox(),
      scala: scala,
      luminosita: luminosita,
    );
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    await tester.pumpWidget(
      conContenitore(
        contenitore,
        MaterialApp(
          theme: app.theme,
          locale: app.locale,
          supportedLocales: app.supportedLocales,
          localizationsDelegates: app.localizationsDelegates,
          builder: app.builder,
          home: const ImpostazioniPage(),
        ),
      ),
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

    await tester.tap(find.text('Codice invito: ABCD2345'));
    await tester.pump();

    expect(copiato, 'ABCD2345');
    expect(find.text('Codice copiato'), findsOneWidget);
  });

  testWidgets('"Esci" toglie i messaggi rimasti sullo schermo', (tester) async {
    await mostra(tester);
    ScaffoldMessenger.of(tester.element(find.text('Esci')))
        .showSnackBar(const SnackBar(content: Text('Spesa pagata')));
    await tester.pumpAndSettle();
    expect(find.text('Spesa pagata'), findsOneWidget);

    await tester.tap(find.text('Esci'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Esci'));
    await tester.pumpAndSettle();

    expect(find.text('Spesa pagata'), findsNothing);
  });

  testWidgets('annullare uscita mantiene account e mostra icona conferma', (
    tester,
  ) async {
    await mostra(tester);
    final step = controller.step;
    await tester.tap(find.text('Esci'));
    await tester.pumpAndSettle();
    expect(find.text('Vuoi uscire dal tuo account?'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is ResizeImage &&
            (widget.image as ResizeImage).imageProvider ==
                const AssetImage('assets/icon/confirm.png'),
      ),
      findsOneWidget,
    );
    expect(controller.step, step);
    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();
    expect(controller.step, step);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Copia'), findsNothing);
  });

  for (final luminosita in Brightness.values) {
    testWidgets('a 1,5× non va in overflow ($luminosita)', (tester) async {
      comeUnTelefono(tester);
      await mostra(tester, scala: 1.5, luminosita: luminosita);

      expect(tester.takeException(), isNull);
    });
  }
}
