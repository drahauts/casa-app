import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'aiuto.dart';

void main() {
  testWidgets(
    'Persone conserva il PNG quadrato prima di compensare i margini',
    (tester) async {
      await mostraNelKit(
        tester,
        const Center(
          child: SizedBox(
            width: 96,
            height: 56,
            child: Center(
              child: ImmagineIcona.illustrata(Immagini.persone, dimensione: 84),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final immagine = find.byType(Image);
      final rettangolo = tester.getRect(immagine);
      expect(rettangolo.width, closeTo(rettangolo.height, 0.01));
      expect(tester.widget<Image>(immagine).fit, BoxFit.contain);
      // Le coordinate includono il letterboxing del PNG 1470×1070 nel quadrato.
      final testa = rettangolo.top + rettangolo.height * (21 + 200) / 1470;
      final clip = tester.getRect(
        find.descendant(
          of: find.byType(ImmagineIcona),
          matching: find.byType(ClipRect),
        ),
      );
      expect(testa, greaterThanOrEqualTo(clip.top));
      expect(tester.takeException(), isNull);
    },
  );
}
