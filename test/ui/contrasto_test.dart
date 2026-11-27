import 'package:casa/ui/colori.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';

import 'contrasto.dart';

void main() {
  for (final (nome, c) in [
    ('scuro', CasaColori.scuro),
    ('chiaro', CasaColori.chiaro),
  ]) {
    // I fondi su cui può stare un testo: sfondo, vetro, bagliori al picco.
    final fondi = <String, Color>{
      'sfondo': c.sfondo,
      'vetro': sopra(c.vetro, c.sfondo),
      'bagliore1': sopra(c.bagliore1, c.sfondo),
      'bagliore2': sopra(c.bagliore2, c.sfondo),
      'vetro+bagliore1': sopra(c.vetro, sopra(c.bagliore1, c.sfondo)),
      'vetro+bagliore2': sopra(c.vetro, sopra(c.bagliore2, c.sfondo)),
    };
    final testi = <String, Color>{
      'testo': c.testo,
      'testoSecondario': c.testoSecondario,
      'primario': c.primario,
      'erroreTesto': c.erroreTesto,
      'successo': c.successo,
    };

    void almeno(double minimo, Color a, Color b, String coppia) {
      final valore = contrasto(a, b);
      expect(
        valore,
        greaterThanOrEqualTo(minimo),
        reason: '$nome: $coppia = ${valore.toStringAsFixed(2)}:1',
      );
    }

    test('$nome: testi ≥ 4,5 su sfondo, vetro e bagliori', () {
      for (final t in testi.entries) {
        for (final f in fondi.entries) {
          almeno(4.5, t.value, f.value, '${t.key} su ${f.key}');
        }
      }
    });

    test('$nome: testi ≥ 4,5 sulla superficie', () {
      for (final t in testi.entries) {
        if (t.key == 'successo') continue;
        almeno(4.5, t.value, c.superficie, '${t.key} su superficie');
      }
    });

    test('$nome: bianco su primarioPieno ed errore ≥ 4,5', () {
      almeno(4.5, c.suPrimario, c.primarioPieno, 'suPrimario su primarioPieno');
      almeno(4.5, c.suPrimario, c.errore, 'suPrimario su errore');
    });

    test('$nome: ogni colore della sfumaturaTotale ≥ 3 sul vetro', () {
      for (final colore in c.sfumaturaTotale.colors) {
        almeno(3, colore, fondi['vetro']!, 'sfumaturaTotale su vetro');
        almeno(
          3,
          colore,
          fondi['vetro+bagliore1']!,
          'sfumaturaTotale su vetro+bagliore1',
        );
      }
    });

    test('$nome: primario ≥ 3 su sfondo e vetro', () {
      almeno(3, c.primario, fondi['sfondo']!, 'primario su sfondo');
      almeno(3, c.primario, fondi['vetro']!, 'primario su vetro');
    });

    test('$nome: riquadri delle categorie', () {
      final vetro = fondi['vetro']!;
      for (final entry in c.categorie.entries) {
        final cat = entry.key.name;
        final colori = entry.value;
        for (final stop in colori.sfondo.colors) {
          final fondo = sopra(stop, c.sfondo);
          almeno(4.5, colori.testo, fondo, '$cat: testo sul riquadro');
          almeno(
            3,
            colori.icona,
            sopra(colori.quadratino, fondo),
            '$cat: icona sul quadratino del riquadro',
          );
          almeno(
            3,
            colori.icona,
            sopra(stop, vetro),
            '$cat: icona sul quadratino delle righe',
          );
        }
      }
    });
  }
}
