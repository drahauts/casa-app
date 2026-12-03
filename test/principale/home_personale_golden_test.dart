import 'dart:io';

import 'package:casa/principale/schermata_casa.dart';
import 'package:casa/sessione/sessione.dart';
import 'package:casa/impostazioni/impostazioni_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui/aiuto.dart';
import '../fakes.dart';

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
    for (final (formato, dimensioni, scala) in [
      ('compatto', const Size(320, 568), 1.5),
      ('telefono', const Size(390, 844), 1.0),
    ]) {
      testWidgets('Profilo $formato ${luminosita.name}', (tester) async {
        tester.view.physicalSize = dimensioni;
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: 24, bottom: 34);
        addTearDown(tester.view.reset);
        final contenitore = await casaCompletata();
        final sessione = contenitore.read(sessioneCorrenteProvider);
        await mostraNelKit(
          tester,
          conContenitore(
            contenitore,
            RepaintBoundary(
              key: const Key('anteprima-profilo'),
              child: SchermataCasa(
                nome: sessione.profilo?.nome,
                nomeCasa: sessione.casaAttiva?.nome,
                walletBuilder: (_) => const SizedBox.shrink(),
                attivitaBuilder: (_, _) => const SizedBox.shrink(),
                profiloBuilder: () => const ImpostazioniPage.integrata(),
              ),
            ),
          ),
          luminosita: luminosita,
          scala: scala,
        );
        await tester.tap(find.text('Profilo'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byKey(const Key('anteprima-profilo')),
          matchesGoldenFile(
            'goldens/profilo_${formato}_${luminosita.name}.png',
          ),
        );
        if (formato == 'compatto') {
          await tester.scrollUntilVisible(
            find.widgetWithText(OutlinedButton, 'Esci'),
            150,
            scrollable: find.descendant(
              of: find.byType(ImpostazioniPage),
              matching: find.byType(Scrollable),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          // Il testo grande a fondo lista supera il 3% di differenze di
          // antialiasing tra Windows e Linux, pur mantenendo lo stesso layout.
          final cartella = Platform.isLinux ? 'goldens/linux' : 'goldens';
          await expectLater(
            find.byKey(const Key('anteprima-profilo')),
            matchesGoldenFile(
              '$cartella/profilo_compatto_fondo_${luminosita.name}.png',
            ),
          );
        }
      });
    }

    testWidgets('Home personale ${luminosita.name}', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 16);
      addTearDown(tester.view.reset);
      final ombrePrima = debugDisableShadows;
      debugDisableShadows = false;
      try {
        final contenitore = await casaCompletata();
        await mostraNelKit(
          tester,
          conContenitore(
            contenitore,
            RepaintBoundary(
              key: const Key('anteprima-home'),
              child: SchermataCasa(
                nome: 'Danila',
                nomeCasa: 'Casa con la mia ragazza',
                walletBuilder: (_) => const SizedBox.shrink(),
                attivitaBuilder: (_, _) => const SizedBox.shrink(),
                profiloBuilder: () => const ImpostazioniPage.integrata(),
              ),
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
