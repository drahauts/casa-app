import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'aiuto.dart';

void main() {
  setUpAll(preparaFormati);

  testWidgets('Saluto mostra il nome e il pulsante Impostazioni', (
    tester,
  ) async {
    var aperte = false;
    await mostraNelKit(
      tester,
      Saluto(nome: 'Danila', onImpostazioni: () => aperte = true),
    );
    expect(find.text('Bentornato,'), findsOneWidget);
    expect(find.text('Danila 👋'), findsOneWidget);
    await tester.tap(find.byTooltip('Impostazioni'));
    expect(aperte, isTrue);
  });

  testWidgets('CardTotale: mese, importo stimato e chip', (tester) async {
    await mostraNelKit(
      tester,
      CardTotale(
        mese: DateTime(2026, 11),
        totale: 1083.9,
        stimato: true,
        scadute: 1,
        spese: 4,
        stimate: 1,
      ),
    );
    expect(find.text('Da pagare a novembre'), findsOneWidget);
    expect(find.text('~1.083,90 €'), findsOneWidget);
    expect(find.text('1 scaduta'), findsOneWidget);
    expect(find.text('4 spese'), findsOneWidget);
    expect(find.text('1 stimata'), findsOneWidget);
  });

  testWidgets('CardTotale: il portafoglio è grande e a destra', (tester) async {
    await mostraNelKit(
      tester,
      CardTotale(mese: DateTime(2026, 11), totale: 765, spese: 3),
    );
    final card = tester.getRect(find.byType(CardTotale));
    final portafoglio = tester.getRect(find.byType(Image));
    expect(portafoglio.width, greaterThan(100));
    expect(portafoglio.left, greaterThan(card.center.dx));
    expect(portafoglio.right, lessThanOrEqualTo(card.right - 15));
  });

  testWidgets('le card illustrate restano leggibili su uno schermo stretto', (
    tester,
  ) async {
    final card = [
      CardTotale(
        mese: DateTime(2026, 11),
        totale: 765,
        scadute: 1,
        spese: 3,
        stimate: 1,
      ),
      RiquadroCategoria(
        categoria: CategoriaSpesa.affitto,
        totale: 700,
        spese: 1,
      ),
      RiquadroCategoria(
        categoria: CategoriaSpesa.condominio,
        totale: 40,
        spese: 1,
      ),
      RiquadroCategoria(
        categoria: CategoriaSpesa.internet,
        totale: 25,
        spese: 1,
      ),
    ];
    for (final elemento in card) {
      await mostraNelKit(
        tester,
        SizedBox(width: 320, child: elemento),
        scala: 1.5,
      );
      expect(
        tester.takeException(),
        isNull,
        reason: 'overflow in ${elemento.runtimeType}',
      );
      if (elemento is RiquadroCategoria) {
        final card = tester.getRect(find.byType(RiquadroCategoria));
        final illustrazione = tester.getRect(find.byType(Image));
        expect(illustrazione.left, greaterThan(card.center.dx));
        expect(illustrazione.top, greaterThan(card.center.dy));
      }
    }
  });

  testWidgets('CardTotale: plurali e niente chip delle scadute se zero', (
    tester,
  ) async {
    await mostraNelKit(
      tester,
      CardTotale(mese: DateTime(2026, 11), totale: 120, spese: 1, stimate: 2),
    );
    expect(find.textContaining('scadut'), findsNothing);
    expect(find.text('1 spesa'), findsOneWidget);
    expect(find.text('2 stimate'), findsOneWidget);
  });

  testWidgets('CardTotale vuota: 0,00 € e Tutto pagato', (tester) async {
    await mostraNelKit(
      tester,
      CardTotale(mese: DateTime(2026, 11), totale: 0, spese: 0),
    );
    expect(find.text('0,00 €'), findsOneWidget);
    expect(find.text('Tutto pagato 🎉'), findsOneWidget);
    expect(find.textContaining('spes'), findsNothing);
  });

  testWidgets('RiquadroCategoria scaduto ha il badge Scaduta e si tocca', (
    tester,
  ) async {
    var toccato = false;
    await mostraNelKit(
      tester,
      RiquadroCategoria(
        categoria: CategoriaSpesa.condominio,
        totale: 120,
        spese: 2,
        scaduta: true,
        onTap: () => toccato = true,
      ),
    );
    expect(find.text('Scaduta'), findsOneWidget);
    expect(find.text('Condominio'), findsOneWidget);
    expect(find.text('120,00 €'), findsOneWidget);
    expect(find.text('2 spese'), findsOneWidget);
    expect(find.byIcon(Icons.apartment_rounded), findsNothing);
    expect(find.byType(Image), findsOneWidget);
    final card = tester.getRect(find.byType(RiquadroCategoria));
    final illustrazione = tester.getRect(find.byType(Image));
    expect(illustrazione.left, greaterThan(card.center.dx));
    expect(illustrazione.top, greaterThan(card.center.dy));
    await tester.tap(find.text('Condominio'));
    expect(toccato, isTrue);
  });

  testWidgets('RiquadroCategoria: il badge Scaduta resta su una riga', (
    tester,
  ) async {
    await mostraNelKit(
      tester,
      const Center(
        child: SizedBox(
          width: 200,
          child: RiquadroCategoria(
            categoria: CategoriaSpesa.condominio,
            totale: 120,
            spese: 1,
            scaduta: true,
          ),
        ),
      ),
    );
    final badge = tester.getSize(find.text('Scaduta'));
    expect(badge.height, lessThan(20), reason: 'il badge è andato a capo');
  });

  testWidgets('RiquadroCategoria: 1 spesa · stimata', (tester) async {
    await mostraNelKit(
      tester,
      const RiquadroCategoria(
        categoria: CategoriaSpesa.luce,
        totale: 84,
        spese: 1,
        stimata: true,
      ),
    );
    expect(find.text('1 spesa · stimata'), findsOneWidget);
    expect(find.text('~84,00 €'), findsOneWidget);
    expect(find.text('Scaduta'), findsNothing);
  });

  List<Widget> quattro() => [
    for (var i = 0; i < 4; i++)
      SizedBox(key: Key('f$i'), height: 100, child: Text('figlio $i')),
  ];

  testWidgets('GrigliaBento: 2 colonne a 1×', (tester) async {
    await mostraNelKit(tester, GrigliaBento(figli: quattro()));
    final a = tester.getTopLeft(find.byKey(const Key('f0')));
    final b = tester.getTopLeft(find.byKey(const Key('f1')));
    expect(a.dy, b.dy);
    expect(a.dx, lessThan(b.dx));
  });

  testWidgets('GrigliaBento: 1 colonna a 1,3×', (tester) async {
    await mostraNelKit(tester, GrigliaBento(figli: quattro()), scala: 1.3);
    final a = tester.getTopLeft(find.byKey(const Key('f0')));
    final b = tester.getTopLeft(find.byKey(const Key('f1')));
    expect(a.dx, b.dx);
    expect(a.dy, lessThan(b.dy));
  });

  testWidgets('GrigliaBento con un numero dispari di figli', (tester) async {
    await mostraNelKit(tester, GrigliaBento(figli: quattro().take(3).toList()));
    expect(tester.takeException(), isNull);
    expect(find.text('figlio 2'), findsOneWidget);
  });

  testWidgets('IntestazioneSezione con azione chiama onAzione', (tester) async {
    var toccato = false;
    await mostraNelKit(
      tester,
      IntestazioneSezione(
        titolo: 'In scadenza',
        azione: 'Vedi tutte',
        onAzione: () => toccato = true,
      ),
    );
    expect(find.text('In scadenza'), findsOneWidget);
    await tester.tap(find.text('Vedi tutte'));
    expect(toccato, isTrue);
  });
}
