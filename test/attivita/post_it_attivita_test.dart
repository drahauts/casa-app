import 'package:casa/attivita/attivita.dart';
import 'package:casa/attivita/post_it_attivita.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui/aiuto.dart';
import '../ui/contrasto.dart';

void main() {
  setUpAll(() async {
    preparaFormati();
    final font = FontLoader('PlusJakartaSans');
    for (final peso in ['Regular', 'Bold']) {
      font.addFont(rootBundle.load('assets/fonts/PlusJakartaSans-$peso.ttf'));
    }
    await font.load();
    final icone = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icone.load();
  });

  final oggi = DateTime(2026, 11, 30);
  final attivita = [
    for (final (i, titolo) in [
      "Cambiare filtro dell’acqua",
      'Controllare la caldaia',
      'Pulire il balcone',
    ].indexed)
      Attivita(
        id: '$i',
        titolo: titolo,
        scadenza: oggi.add(Duration(days: i == 2 ? 3 : i)),
        creataIl: oggi,
      ),
  ];

  test(
    'testi e caselle restano leggibili su tutte le sfumature della carta',
    () {
      for (final colori in CasaColori.postIt) {
        for (final fondo in colori.superficie.colors) {
          for (final inchiostro in [
            CasaColori.chiaro.testo,
            CasaColori.testoSecondarioCarta,
            CasaColori.erroreCarta,
          ]) {
            expect(contrasto(inchiostro, fondo), greaterThanOrEqualTo(4.5));
          }
          expect(
            contrasto(CasaColori.chiaro.testoSecondario, fondo),
            greaterThanOrEqualTo(3),
          );
        }
      }
    },
  );

  for (final larghezza in [320.0, 375.0, 480.0, 800.0]) {
    for (final scala in [0.8, 1.0, 1.5, 2.0]) {
      for (final luminosita in Brightness.values) {
        testWidgets('misura e tocchi: $larghezza, $scala×, $luminosita', (
          tester,
        ) async {
          tester.view.physicalSize = Size(larghezza, 600);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final lunga = Attivita(
            id: 'lunga',
            titolo:
                'Chiamare il tecnico della caldaia per la revisione annuale',
            scadenza: oggi,
            inizioMinuti: scala < 1 ? null : 8 * 60,
            fineMinuti: scala < 1 ? null : 18 * 60,
            priorita: scala < 1 ? null : PrioritaAttivita.alta,
            creataIl: oggi,
          );
          var aperte = 0;
          var completate = 0;
          late double altezzaPrevista;
          await mostraNelKit(
            tester,
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(Spazi.l),
                child: LayoutBuilder(
                  builder: (context, vincoli) {
                    altezzaPrevista = PostItAttivita.altezza(
                      context,
                      lunga,
                      oggi,
                      vincoli.maxWidth,
                    );
                    return PostItAttivita(
                      attivita: lunga,
                      oggi: oggi,
                      indice: 0,
                      onApri: () => aperte++,
                      onCompleta: () => completate++,
                    );
                  },
                ),
              ),
            ),
            scala: scala,
            luminosita: luminosita,
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(
            tester.getSize(find.byType(PostItAttivita)).height,
            inInclusiveRange(altezzaPrevista - 1, altezzaPrevista),
          );
          await tester.tap(find.byKey(const Key('casella-attivita')));
          expect(completate, 1);
          expect(aperte, 0);
          await tester.tap(find.text(lunga.titolo));
          expect(aperte, 1);
          expect(completate, 1);
        });
      }
    }
  }

  for (final luminosita in Brightness.values) {
    testWidgets('carta, pieghe e puntine: ${luminosita.name}', (tester) async {
      final ombrePrima = debugDisableShadows;
      debugDisableShadows = false;
      try {
        tester.view.physicalSize = const Size(390, 420);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await mostraNelKit(
          tester,
          RepaintBoundary(
            key: const Key('anteprima-post-it'),
            child: SfondoCasa(
              child: Padding(
                padding: const EdgeInsets.all(Spazi.l),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < attivita.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Spazi.m),
                        child: PostItAttivita(
                          attivita: attivita[i],
                          oggi: oggi,
                          indice: i,
                          onApri: () {},
                          onCompleta: () {},
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          luminosita: luminosita,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await expectLater(
          find.byKey(const Key('anteprima-post-it')),
          matchesGoldenFile('goldens/post_it_${luminosita.name}.png'),
        );
      } finally {
        debugDisableShadows = ombrePrima;
      }
    });
  }
}
