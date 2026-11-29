import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'aiuto.dart';

void main() {
  setUpAll(preparaFormati);

  /// [quante] categorie: dopo le 8 vere si ricomincia (il carosello non
  /// sa quante categorie esistono).
  List<DatiRiquadroCategoria> dati(
    int quante, {
    num importo = 25,
    Brightness luminosita = Brightness.dark,
  }) {
    final colori = luminosita == Brightness.dark
        ? CasaColori.scuro
        : CasaColori.chiaro;
    return [
      for (var i = 0; i < quante; i++)
        DatiRiquadroCategoria.perCategoria(
          categoria: CategoriaSpesa.values[i % CategoriaSpesa.values.length],
          importo: importo,
          colori:
              colori.categorie[CategoriaSpesa.values[i %
                  CategoriaSpesa.values.length]]!,
        ),
    ];
  }

  /// Un telefono largo [larghezza] dp (lo schermo di test è 800×600).
  void telefono(WidgetTester tester, {double larghezza = 360}) {
    tester.view.devicePixelRatio = 3;
    tester.view.physicalSize = Size(larghezza * 3, 800 * 3);
    addTearDown(tester.view.reset);
  }

  Future<void> mostra(
    WidgetTester tester,
    List<DatiRiquadroCategoria> categorie, {
    ValueChanged<CategoriaSpesa>? onCategoria,
    VoidCallback? onAggiungi,
    Brightness luminosita = Brightness.dark,
    double scala = 1,
  }) async {
    await mostraNelKit(
      tester,
      ListView(
        padding: const EdgeInsets.all(Spazi.l),
        children: [
          CaroselloCategorie(
            categorie: categorie,
            onCategoria: onCategoria ?? (_) {},
            onAggiungi: onAggiungi,
          ),
          const Text('Sotto il carosello'),
          // Contenuto alto: la pagina deve poter scorrere in verticale.
          const SizedBox(height: 1500),
        ],
      ),
      luminosita: luminosita,
      scala: scala,
    );
    await tester.pumpAndSettle();
  }

  double altezzaCarosello(WidgetTester tester) =>
      tester.getSize(find.byType(PageView)).height;

  testWidgets('0 categorie: niente carosello e niente puntini', (tester) async {
    telefono(tester);
    await mostra(tester, dati(0));
    expect(find.byType(PageView), findsNothing);
    expect(find.byType(IndicatorePassi), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final (quante, pagine, primaPagina) in [
    (1, 1, 1),
    (2, 1, 2),
    (3, 1, 3),
    (4, 1, 4),
    (5, 2, 4),
    (8, 2, 4),
    (12, 3, 4),
    (13, 4, 4),
  ]) {
    testWidgets('$quante categorie → $pagine pagine, $primaPagina card', (
      tester,
    ) async {
      telefono(tester);
      await mostra(tester, dati(quante));

      expect(tester.takeException(), isNull);
      expect(find.byType(RiquadroCategoria), findsNWidgets(primaPagina));
      final puntini = find.byType(IndicatorePassi);
      if (pagine == 1) {
        expect(puntini, findsNothing);
      } else {
        expect(tester.widget<IndicatorePassi>(puntini).totale, pagine);
      }
    });
  }

  for (final (quante, conPiu, pagine) in [
    (0, true, 1),
    (1, true, 1),
    (3, true, 1),
    (4, false, 1),
    (5, true, 2),
    (7, true, 2),
    (8, false, 2),
  ]) {
    testWidgets('$quante categorie: card "+" ${conPiu ? 'sì' : 'no'}', (
      tester,
    ) async {
      telefono(tester);
      var aggiunte = 0;
      await mostra(tester, dati(quante), onAggiungi: () => aggiunte++);
      expect(tester.takeException(), isNull);
      if (pagine > 1) {
        expect(
          tester.widget<IndicatorePassi>(find.byType(IndicatorePassi)).totale,
          pagine,
        );
        await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
        await tester.pumpAndSettle();
      } else {
        expect(find.byType(IndicatorePassi), findsNothing);
      }
      final piu = find.byType(RiquadroAggiungi);
      expect(piu, conPiu ? findsOneWidget : findsNothing);
      if (!conPiu) return;
      if (quante > 0) {
        // Grande come le card delle categorie accanto.
        final ultima = tester.getSize(find.byType(RiquadroCategoria).last);
        expect(tester.getSize(piu), ultima);
      }
      await tester.tap(piu);
      expect(aggiunte, 1);
    });
  }

  testWidgets('l\'altezza non cresce con il numero di categorie', (
    tester,
  ) async {
    telefono(tester);
    await mostra(tester, dati(4));
    final quattro = altezzaCarosello(tester);
    await mostra(tester, dati(12));
    expect(altezzaCarosello(tester), quattro);

    // Una o due categorie: una riga sola, la sezione è più bassa.
    await mostra(tester, dati(2));
    expect(altezzaCarosello(tester), lessThan(quattro));
  });

  testWidgets('card 2×2 con il rapporto del token, testo e immagine separati', (
    tester,
  ) async {
    telefono(tester);
    await mostra(tester, dati(4));

    final card = find.byType(RiquadroCategoria);
    final prima = tester.getRect(card.at(0));
    expect(prima.width / prima.height, closeTo(Misure.aspettoRiquadro, 0.01));
    // Due colonne: la seconda card sta a destra della prima, la terza sotto.
    expect(tester.getRect(card.at(1)).left, greaterThan(prima.right));
    expect(tester.getRect(card.at(2)).top, greaterThan(prima.bottom));

    // L'immagine sta in basso a destra e non tocca il testo: al massimo il
    // suo angolo trasparente in alto a sinistra sta accanto all'importo.
    final importo = tester.getRect(
      find.descendant(of: card.at(0), matching: find.byType(FittedBox)),
    );
    final immagine = tester.getRect(
      find.descendant(of: card.at(0), matching: find.byType(Image)),
    );
    expect(
      immagine.right,
      closeTo(prima.right - Misure.margineIllustrazione, 1),
    );
    expect(
      immagine.bottom,
      closeTo(prima.bottom - Misure.margineIllustrazione, 1),
    );
    const angolo = Misure.angoloLiberoIllustrazione;
    final pieno = Rect.fromLTRB(
      immagine.left + immagine.width * angolo,
      immagine.top + immagine.height * angolo,
      immagine.right,
      immagine.bottom,
    );
    expect(pieno.overlaps(importo), isFalse);
    // Più grande della vecchia fascia sotto il testo (~40 px).
    expect(immagine.height, greaterThan(50));
  });

  testWidgets('swipe orizzontale: cambia il gruppo di 4 e il puntino', (
    tester,
  ) async {
    telefono(tester);
    await mostra(tester, dati(12));
    IndicatorePassi puntini() =>
        tester.widget<IndicatorePassi>(find.byType(IndicatorePassi));
    expect(puntini().attivo, 0);
    expect(find.text('Affitto'), findsOneWidget);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(puntini().attivo, 1);
    expect(find.text('Acqua'), findsOneWidget); // la 5ª categoria
    expect(find.text('Affitto'), findsNothing);

    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(puntini().attivo, 2);
    // La 9ª categoria (l'elenco ricomincia): di nuovo Affitto.
    expect(find.text('Affitto'), findsOneWidget);
  });

  testWidgets('lo scorrimento verticale resta della pagina', (tester) async {
    telefono(tester);
    await mostra(tester, dati(8));
    final prima = tester.getTopLeft(find.byType(PageView)).dy;
    await tester.drag(find.byType(PageView), const Offset(0, -100));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.byType(PageView)).dy, lessThan(prima));
  });

  testWidgets('toccare una card chiama onCategoria con la sua categoria', (
    tester,
  ) async {
    telefono(tester);
    CategoriaSpesa? toccata;
    await mostra(tester, dati(3), onCategoria: (c) => toccata = c);
    await tester.tap(find.text('Luce'));
    expect(toccata, CategoriaSpesa.luce);
  });

  testWidgets('le categorie diminuiscono mentre si è sull\'ultima pagina', (
    tester,
  ) async {
    telefono(tester);
    await mostra(tester, dati(12));
    for (var i = 0; i < 2; i++) {
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
    }
    await mostra(tester, dati(6));
    expect(tester.takeException(), isNull);
    final puntini = tester.widget<IndicatorePassi>(
      find.byType(IndicatorePassi),
    );
    expect(puntini.totale, 2);
    expect(puntini.attivo, 1);
    expect(find.text('Acqua'), findsOneWidget);

    await mostra(tester, dati(2));
    expect(tester.takeException(), isNull);
    expect(find.byType(IndicatorePassi), findsNothing);
    expect(find.byType(RiquadroCategoria), findsNWidgets(2));
  });

  for (final larghezza in [320.0, 360.0, 412.0]) {
    for (final luminosita in Brightness.values) {
      testWidgets(
        'nessun overflow a $larghezza dp, ${luminosita.name}, importi alti',
        (tester) async {
          telefono(tester, larghezza: larghezza);
          await mostra(
            tester,
            dati(8, importo: 1234567.89, luminosita: luminosita),
            luminosita: luminosita,
          );
          expect(tester.takeException(), isNull);
          // "Manutenzione" è il titolo più lungo.
          await tester.fling(
            find.byType(PageView),
            const Offset(-300, 0),
            1000,
          );
          await tester.pumpAndSettle();
          expect(find.text('Manutenzione'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final scala in [1.2, 1.3, 1.5]) {
    testWidgets('testo a $scala×: niente overflow', (tester) async {
      telefono(tester);
      await mostra(tester, dati(8, importo: 9999.99), scala: scala);
      expect(tester.takeException(), isNull);
      if (scala >= Misure.scalaUnaColonna) {
        // Una colonna: 2 card per pagina, una sotto l'altra.
        expect(find.byType(RiquadroCategoria), findsNWidgets(2));
        expect(
          tester.widget<IndicatorePassi>(find.byType(IndicatorePassi)).totale,
          4,
        );
      }
    });
  }

  testWidgets('i puntini si leggono "Pagina 1 di 2"', (tester) async {
    telefono(tester);
    await mostra(tester, dati(5));
    expect(find.bySemanticsLabel('Pagina 1 di 2'), findsOneWidget);
  });

  testWidgets('ogni card ha un vero gradiente a due colori diversi', (
    tester,
  ) async {
    for (final c in [CasaColori.scuro, CasaColori.chiaro]) {
      for (final colori in c.categorie.values) {
        expect(colori.sfondo.colors, hasLength(greaterThanOrEqualTo(2)));
        expect(colori.sfondo.colors.first, isNot(colori.sfondo.colors.last));
      }
    }
  });
}
