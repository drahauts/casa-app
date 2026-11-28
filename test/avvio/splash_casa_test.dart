import 'package:casa/avvio/splash_casa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Finder semantica(String etichetta) => find.byWidgetPredicate(
  (widget) => widget is Semantics && widget.properties.label == etichetta,
);

void main() {
  testWidgets('usa casa e icone PNG e termina dopo circa cinque secondi', (
    tester,
  ) async {
    var completamenti = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: SplashCasa(
          caricamentoInCorso: true,
          onAnimazioneCompletata: () => completamenti++,
        ),
      ),
    );

    expect(find.byKey(const ValueKey('casa-splash')), findsOneWidget);
    for (final nome in [
      'wallet',
      'water',
      'fire',
      'luce',
      'condominio',
      'Wi‑Fi',
      'calenar',
      'receipe',
    ]) {
      expect(find.byKey(ValueKey('icona-avvio-$nome')), findsOneWidget);
    }
    expect(semantica('Casa costruita'), findsNothing);

    await tester.pump(const Duration(seconds: 4, milliseconds: 900));
    expect(completamenti, 0);

    await tester.pump(const Duration(milliseconds: 200));
    expect(completamenti, 1);
    expect(semantica('Casa costruita'), findsOneWidget);
  });

  testWidgets('con animazioni ridotte completa senza attese', (tester) async {
    var completamenti = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: SplashCasa(
            caricamentoInCorso: false,
            onAnimazioneCompletata: () => completamenti++,
          ),
        ),
      ),
    );
    await tester.pump();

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
