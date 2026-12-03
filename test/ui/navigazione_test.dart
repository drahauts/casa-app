import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'aiuto.dart';

void main() {
  Widget barra({
    SchedaCasa attiva = SchedaCasa.home,
    ValueChanged<SchedaCasa>? onCambia,
    VoidCallback? onPiu,
  }) => Align(
    alignment: Alignment.bottomCenter,
    child: BarraCasa(
      attiva: attiva,
      onCambia: onCambia ?? (_) {},
      onPiu: onPiu ?? () {},
    ),
  );

  testWidgets('BarraCasa: toccare Spese chiama onCambia(spese)', (
    tester,
  ) async {
    SchedaCasa? scelta;
    await mostraNelKit(tester, barra(onCambia: (s) => scelta = s));
    await tester.tap(find.text('Spese'));
    expect(scelta, SchedaCasa.spese);
  });

  testWidgets('BarraCasa: 3 voci con le icone, Attività non c’è', (
    tester,
  ) async {
    await mostraNelKit(tester, barra());
    for (final s in SchedaCasa.values) {
      expect(find.text(s.etichetta), findsOneWidget);
      expect(find.byIcon(s.icona), findsOneWidget);
    }
    expect(find.text('Attività'), findsNothing);
  });

  testWidgets('BarraCasa: il + resta al centro con tre voci', (tester) async {
    await mostraNelKit(tester, barra());
    expect(
      tester.getCenter(find.byKey(const Key('cerchio-piu'))).dx,
      closeTo(tester.getCenter(find.byType(BarraCasa)).dx, 0.5),
    );
    // Home e Spese a sinistra del +, Storico a destra.
    final piu = tester.getCenter(find.byKey(const Key('cerchio-piu'))).dx;
    expect(tester.getCenter(find.text('Home')).dx, lessThan(piu));
    expect(tester.getCenter(find.text('Spese')).dx, lessThan(piu));
    expect(tester.getCenter(find.text('Storico')).dx, greaterThan(piu));
  });

  testWidgets('BarraCasa: la voce attiva è selezionata per lo screen reader', (
    tester,
  ) async {
    await mostraNelKit(tester, barra(attiva: SchedaCasa.home));
    expect(
      tester.getSemantics(find.bySemanticsLabel('Home')),
      isSemantics(label: 'Home', isSelected: true),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Spese')),
      isSemantics(label: 'Spese', isSelected: false),
    );
  });

  testWidgets('BarraCasa: le voci sono "schede" per lo screen reader', (
    tester,
  ) async {
    await mostraNelKit(tester, barra(attiva: SchedaCasa.spese));
    for (final s in SchedaCasa.values) {
      final nodo = tester.getSemantics(find.bySemanticsLabel(s.etichetta));
      expect(nodo.getSemanticsData().role, SemanticsRole.tab);
      expect(nodo.parent!.getSemanticsData().role, SemanticsRole.tabBar);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('BarraCasa: ogni voce ha un\'area di almeno 48', (tester) async {
    await mostraNelKit(tester, barra());
    for (final s in SchedaCasa.values) {
      final area = tester.getSize(find.byKey(ValueKey(s)));
      expect(area.height, greaterThanOrEqualTo(48));
      expect(area.width, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('BarraCasa: il + chiama onPiu', (tester) async {
    var premuto = false;
    await mostraNelKit(tester, barra(onPiu: () => premuto = true));
    await tester.tap(find.byTooltip('Aggiungi'));
    expect(premuto, isTrue);
  });

  testWidgets('BarraCasa ha la sfocatura (l\'unica del kit)', (tester) async {
    await mostraNelKit(tester, barra());
    expect(find.byType(BackdropFilter), findsOneWidget);
  });

  testWidgets('PulsantePiu: cerchio di 52 con l\'icona add', (tester) async {
    await mostraNelKit(tester, Center(child: PulsantePiu(onPressed: () {})));
    expect(find.byIcon(Icons.add_rounded), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('cerchio-piu'))),
      const Size(52, 52),
    );
  });

  testWidgets('PiuGalleggiante: il + dove sta nella BarraCasa', (tester) async {
    var premuto = false;
    await mostraNelKit(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: PiuGalleggiante(onPressed: () => premuto = true),
      ),
    );
    final daSolo = tester.getRect(find.byKey(const Key('cerchio-piu')));
    await tester.tap(find.byTooltip('Aggiungi'));
    expect(premuto, isTrue);

    // Nella barra il + sta (quasi) nello stesso punto: la barra vera può
    // essere qualche pixel più alta della minima, se il testo lo chiede.
    await mostraNelKit(tester, barra());
    final inBarra = tester.getRect(find.byKey(const Key('cerchio-piu')));
    expect(inBarra.size, daSolo.size);
    expect(inBarra.center.dx, daSolo.center.dx);
    expect(inBarra.center.dy, closeTo(daSolo.center.dy, 4));
  });


  for (final luminosita in Brightness.values) {
    testWidgets('BarraCasa a 1,5× non va in overflow ($luminosita)', (
      tester,
    ) async {
      await mostraNelKit(tester, barra(), scala: 1.5, luminosita: luminosita);
      expect(tester.takeException(), isNull);
    });
  }
}
