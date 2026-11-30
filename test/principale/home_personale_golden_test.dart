import 'package:casa/principale/home_personale_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui/aiuto.dart';

void main() {
  setUpAll(() async {
    final font = FontLoader('PlusJakartaSans');
    for (final peso in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
      font.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$peso.ttf'));
    }
    await font.load();
    await (FontLoader(
      'MaterialIcons',
    )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  });

  for (final luminosita in Brightness.values) {
    testWidgets('Home personale ${luminosita.name}', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 16);
      addTearDown(tester.view.reset);
      final ombrePrima = debugDisableShadows;
      debugDisableShadows = false;
      try {
        await mostraNelKit(
          tester,
          RepaintBoundary(
            key: const Key('anteprima-home'),
            child: HomePersonalePage(
              nome: 'Danila',
              nomeCasa: 'Casa con la mia ragazza',
              onWallet: () {},
              onHome: () {},
            ),
          ),
          luminosita: luminosita,
        );
        await tester.runAsync(() async {
          for (final elemento in find.byType(Image).evaluate()) {
            await precacheImage((elemento.widget as Image).image, elemento);
          }
        });
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byKey(const Key('anteprima-home')),
          matchesGoldenFile('goldens/home_personale_${luminosita.name}.png'),
        );
      } finally {
        debugDisableShadows = ombrePrima;
      }
    });
  }
}
