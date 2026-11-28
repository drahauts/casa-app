import 'package:casa/avvio/splash_casa.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Finder semantica(String etichetta) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == etichetta,
);

Future<void> aspettaPrimoFotogramma(WidgetTester tester) async {
  await tester.runAsync(() async {
    await rootBundle.load('assets/casa_house_build_splash.gif');
  });
  final animazione = semantica('Costruzione della casa');
  for (var tentativo = 0; tentativo < 100; tentativo++) {
    await tester.pump();
    if (animazione.evaluate().isNotEmpty) return;
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
  }
  fail('La GIF non ha mostrato il primo fotogramma entro 2 secondi.');
}

void main() {
  testWidgets('riproduce una volta la GIF e poi mostra il PNG', (tester) async {
    var completamenti = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: SplashCasa(
          caricamentoInCorso: false,
          onAnimazioneCompletata: () => completamenti++,
        ),
      ),
    );
    await aspettaPrimoFotogramma(tester);

    expect(semantica('Costruzione della casa'), findsOneWidget);
    expect(semantica('Casa costruita'), findsNothing);

    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }

    expect(semantica('Costruzione della casa'), findsNothing);
    expect(semantica('Casa costruita'), findsOneWidget);
    expect(completamenti, 1);

    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(completamenti, 1);
  });

  testWidgets('con animazioni ridotte mostra subito il PNG', (tester) async {
    var completamenti = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: SplashCasa(
              caricamentoInCorso: false,
              onAnimazioneCompletata: () => completamenti++,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(semantica('Costruzione della casa'), findsNothing);
    expect(semantica('Casa costruita'), findsOneWidget);
    expect(completamenti, 1);
  });

  testWidgets('la casa resta dentro lo schermo in verticale e in orizzontale', (
    tester,
  ) async {
    for (final size in [const Size(320, 568), const Size(900, 400)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          home: SplashCasa(
            caricamentoInCorso: false,
            onAnimazioneCompletata: () {},
          ),
        ),
      );
      await aspettaPrimoFotogramma(tester);

      final rect = tester.getRect(find.byKey(const ValueKey('casa-splash')));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(size.width));
      expect(rect.bottom, lessThanOrEqualTo(size.height));
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
