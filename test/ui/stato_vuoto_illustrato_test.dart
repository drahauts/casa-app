import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'aiuto.dart';

Widget _schermata(String asset, String etichetta, VoidCallback onAzione) =>
    RepaintBoundary(
      key: const Key('anteprima-vuoto'),
      child: SfondoCasa(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          extendBody: true,
          body: SafeArea(
            bottom: false,
            child: StatoVuoto.illustrato(
              immagine: asset,
              azione: etichetta,
              onAzione: onAzione,
            ),
          ),
          // Spese sta nel Wallet, con la barra; Attività ha solo il +.
          bottomNavigationBar: SafeArea(
            top: false,
            child: asset == Immagini.calendario
                ? PiuGalleggiante(onPressed: () {})
                : BarraCasa(
                    attiva: SchedaCasa.spese,
                    onCambia: (_) {},
                    onPiu: () {},
                  ),
          ),
        ),
      ),
    );

Future<void> _caricaImmagini(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final elemento in find.byType(Image).evaluate()) {
      await precacheImage((elemento.widget as Image).image, elemento);
    }
  });
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    final font = FontLoader('PlusJakartaSans');
    for (final peso in ['Regular', 'Medium', 'Bold']) {
      font.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$peso.ttf'));
    }
    await font.load();
    final icone = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icone.load();
  });

  for (final luminosita in Brightness.values) {
    for (final (nome, asset, etichetta) in [
      ('spese', Immagini.portafoglio, 'Nuova spesa'),
      ('attivita', Immagini.calendario, 'Nuova attività'),
    ]) {
      testWidgets('anteprima $nome ${luminosita.name}', (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = const FakeViewPadding(top: 24, bottom: 16);
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPadding);
        final ombrePrima = debugDisableShadows;
        debugDisableShadows = false;
        try {
          await mostraNelKit(
            tester,
            _schermata(asset, etichetta, () {}),
            luminosita: luminosita,
          );
          await _caricaImmagini(tester);
          expect(tester.takeException(), isNull);
          await expectLater(
            find.byKey(const Key('anteprima-vuoto')),
            matchesGoldenFile('goldens/vuoto_${nome}_${luminosita.name}.png'),
          );
        } finally {
          debugDisableShadows = ombrePrima;
        }
      });
    }

    for (final dimensioni in [
      const Size(320, 480),
      const Size(375, 667),
      const Size(844, 390),
    ]) {
      for (final scala in [1.0, 2.0]) {
        testWidgets('responsive $dimensioni $scala× $luminosita', (
          tester,
        ) async {
          tester.view.physicalSize = dimensioni;
          tester.view.devicePixelRatio = 1;
          tester.view.padding = const FakeViewPadding(top: 24, bottom: 16);
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          addTearDown(tester.view.resetPadding);
          var aggiunte = 0;
          await mostraNelKit(
            tester,
            _schermata(Immagini.calendario, 'Nuova attività', () => aggiunte++),
            luminosita: luminosita,
            scala: scala,
          );
          await _caricaImmagini(tester);
          final pulsante = find.byType(PulsantePrimario);
          await tester.ensureVisible(pulsante);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(
            tester.getCenter(pulsante).dx,
            closeTo(dimensioni.width / 2, 1),
          );
          final illustrazione = find.byWidgetPredicate(
            (w) => w is ImmagineIcona && w.percorso == Immagini.calendario,
          );
          expect(
            tester.getCenter(illustrazione).dx,
            closeTo(dimensioni.width / 2, 1),
          );
          final cima = tester.getTopLeft(illustrazione).dy;
          final fondo = tester.getBottomLeft(pulsante).dy;
          final cimaBarra = tester.getTopLeft(find.byType(PiuGalleggiante)).dy;
          if (fondo - cima + Spazi.l * 2 <= cimaBarra - 24) {
            expect((cima + fondo) / 2, closeTo((24 + cimaBarra) / 2, 1));
          }
          expect(
            tester.getBottomLeft(pulsante).dy,
            lessThanOrEqualTo(cimaBarra),
          );
          expect(tester.getSize(pulsante).height, greaterThanOrEqualTo(48));
          await tester.tap(find.text('Nuova attività'));
          expect(aggiunte, 1);
        });
      }
    }
  }
}
