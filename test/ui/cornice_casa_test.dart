import 'package:casa/ui/cornice_casa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<double> scalaDentro(WidgetTester tester, double scalaTelefono) async {
    late double letta;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scalaTelefono)),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: CorniceCasa(
            child: Builder(
              builder: (context) {
                letta = MediaQuery.textScalerOf(context).scale(10);
                return const SizedBox();
              },
            ),
          ),
        ),
      ),
    );
    return letta;
  }

  testWidgets('il testo si ferma a 1,5×', (tester) async {
    expect(await scalaDentro(tester, 2), 15);
  });

  testWidgets('il testo a 1,2× resta 1,2×', (tester) async {
    expect(await scalaDentro(tester, 1.2), 12);
  });

  testWidgets('in una finestra di 1200 px il contenuto è largo 480', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(
        home: CorniceCasa(child: SizedBox.expand(key: Key('figlio'))),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('figlio'))).width, 480);
  });
}
