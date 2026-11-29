import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'aiuto.dart';

void main() {
  setUpAll(preparaFormati);
  for (final tema in Brightness.values) {
    for (final larghezza in [320.0, 390.0, 480.0]) {
      for (final scala in [1.0, 1.5]) {
        testWidgets('scadenze leggibili: $tema, $larghezza, $scala', (
          tester,
        ) async {
          tester.view.physicalSize = Size(larghezza, 1200);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);
          final oggi = DateTime(2026, 11, 29);
          await mostraNelKit(
            tester,
            ListView(
              children: [
                CaroselloCategorie(
                  categorie: [
                    DatiRiquadroCategoria.perCategoria(
                      categoria: CategoriaSpesa.condominio,
                      importo: 123456.78,
                      colori:
                          (tema == Brightness.dark
                                  ? CasaColori.scuro
                                  : CasaColori.chiaro)
                              .categorie[CategoriaSpesa.condominio]!,
                      scadenza: oggi,
                      oggi: oggi,
                    ),
                  ],
                  onCategoria: (_) {},
                ),
                CardScadenze(pagamenti: 123, totale: 123456.78, onTap: () {}),
                RigaAttivita(
                  titolo: 'Controllare tutti i filtri della caldaia e del depuratore',
                  oggi: oggi,
                  scadenza: oggi,
                  onTap: () {},
                  onFatta: () {},
                ),
              ],
            ),
            scala: scala,
            luminosita: tema,
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
          expect(find.text('Scade oggi'), findsOneWidget);
          expect(find.text('Oggi'), findsOneWidget);
          expect(find.byType(Chip), findsNothing);
          final card = tester.getRect(find.byType(RiquadroCategoria));
          final testo = tester.getRect(find.byType(IndicazioneScadenza).first);
          expect(testo.bottom, lessThanOrEqualTo(card.bottom));
          expect(testo.height, greaterThan(0));
        });
      }
    }
  }
}
