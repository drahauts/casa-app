import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'aiuto.dart';

/// Il colore con cui viene disegnata davvero l'etichetta [testo].
Color? coloreEtichetta(WidgetTester tester, String testo) {
  final paragrafo = tester.renderObject<RenderParagraph>(find.text(testo));
  return paragrafo.text.style?.color;
}

void main() {
  for (final luminosita in Brightness.values) {
    testWidgets('FilterChip: etichetta leggibile nel tema ${luminosita.name}', (
      tester,
    ) async {
      await mostraNelKit(
        tester,
        Wrap(
          children: [
            FilterChip(label: const Text('Spenta'), onSelected: (_) {}),
            FilterChip(
              label: const Text('Accesa'),
              selected: true,
              onSelected: (_) {},
            ),
          ],
        ),
        luminosita: luminosita,
      );
      final c = CasaColori.of(tester.element(find.text('Spenta')));
      expect(coloreEtichetta(tester, 'Spenta'), c.testo);
      expect(coloreEtichetta(tester, 'Accesa'), c.suPrimario);
    });
  }
}
