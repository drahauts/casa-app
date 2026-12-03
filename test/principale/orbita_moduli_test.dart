import 'package:casa/principale/schermate/orbita_moduli.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('calcolaOrbita', () {
    // Larghezze utili della Home (schermo meno i margini): 320, 390 e 480 px.
    // Per ogni larghezza: moduli e centro con testo normale e con testo 1,5×,
    // nell'ordine Wallet, Attività, Persone, Impostazioni, Archivio.
    List<Size> moduli(double larghezza, double scala) {
      final tetto = larghezza * 0.3;
      final icona = (larghezza * 0.23).clamp(48.0, 96.0);
      final altezza = icona + 4 + 20 * scala + 8;
      return [
        for (final etichetta in [52.0, 56.0, 60.0, 92.0, 62.0])
          Size((etichetta * scala + 12).clamp(icona + 8, tetto), altezza),
      ];
    }

    // Come nel widget: la Casa non supera lo spazio tra i moduli laterali.
    Size centro(double larghezza, double scala) {
      final casa = [
        (larghezza * 0.36).clamp(88.0, 150.0),
        larghezzaLiberaAlCentro(
          larghezza: larghezza,
          moduli: moduli(larghezza, scala),
        ),
      ].reduce((a, b) => a < b ? a : b);
      return Size(casa, casa + 4 + 2 * 22 * scala);
    }

    for (final larghezza in [272.0, 342.0, 432.0]) {
      for (final scala in [1.0, 1.5]) {
        test('$larghezza px, testo $scala×: niente sovrapposizioni', () {
          final orbita = calcolaOrbita(
            larghezza: larghezza,
            moduli: moduli(larghezza, scala),
            centro: centro(larghezza, scala),
          );
          final tutti = [orbita.centro, ...orbita.moduli];
          expect(orbita.moduli, hasLength(5));
          for (var i = 0; i < tutti.length; i++) {
            final r = tutti[i];
            expect(r.left, greaterThanOrEqualTo(-0.001), reason: 'elemento $i');
            expect(r.right, lessThanOrEqualTo(larghezza + 0.001));
            expect(r.top, greaterThanOrEqualTo(-0.001));
            expect(r.bottom, lessThanOrEqualTo(orbita.altezza + 0.001));
            for (var j = i + 1; j < tutti.length; j++) {
              expect(
                r.overlaps(tutti[j]),
                isFalse,
                reason: 'elementi $i e $j si sovrappongono',
              );
            }
          }
          // Resta un'orbita compatta: non più alta di 1,7 volte la larghezza
          // (il caso limite è 320 px con testo 1,5×).
          expect(orbita.altezza, lessThanOrEqualTo(larghezza * 1.7));
        });
      }
    }

    test('il primo modulo è in alto a sinistra, poi in senso orario', () {
      final orbita = calcolaOrbita(
        larghezza: 342,
        moduli: moduli(342, 1),
        centro: centro(342, 1),
      );
      final c = orbita.centro.center;
      final [primo, secondo, terzo, quarto, quinto] = [
        for (final m in orbita.moduli) m.center,
      ];
      expect(primo.dx, lessThan(c.dx));
      expect(primo.dy, lessThan(c.dy));
      expect(secondo.dx, greaterThan(c.dx));
      expect(secondo.dy, lessThan(c.dy));
      expect(terzo.dx, greaterThan(c.dx));
      // Il quarto è in basso, al centro.
      expect(quarto.dx, closeTo(c.dx, 0.001));
      expect(quarto.dy, greaterThan(c.dy));
      expect(quinto.dx, lessThan(c.dx));
    });

    test('con elementi più alti l’orbita si allunga invece di sovrapporli', () {
      double altezza(double h) => calcolaOrbita(
        larghezza: 342,
        moduli: [for (final m in moduli(342, 1)) Size(m.width, h)],
        centro: centro(342, 1),
      ).altezza;
      expect(altezza(160), greaterThan(altezza(90)));
    });

    test('i moduli stanno sull’ellisse disegnata', () {
      final orbita = calcolaOrbita(
        larghezza: 342,
        moduli: moduli(342, 1),
        centro: centro(342, 1),
      );
      for (final modulo in orbita.moduli) {
        final p = modulo.center - orbita.centroEllisse;
        final valore =
            (p.dx * p.dx) / (orbita.raggioX * orbita.raggioX) +
            (p.dy * p.dy) / (orbita.raggioY * orbita.raggioY);
        expect(valore, closeTo(1, 0.0001));
      }
    });
  });
}
