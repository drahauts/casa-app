import 'package:casa/attivita/attivita.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/storico/storico_controller.dart';
import 'package:casa/storico/storico_page.dart';
import 'package:casa/storico/voce_storico.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../ui/aiuto.dart';

void main() {
  setUpAll(preparaFormati);

  late FakeSpeseRepository spese;
  late FakeAttivitaRepository attivita;
  late StoricoController controller;
  VoceStorico? aperta;

  setUp(() {
    spese = FakeSpeseRepository(
      spese: [
        Spesa(
          id: 's1',
          titolo: 'Bolletta luce',
          importo: 84,
          categoria: CategoriaSpesa.luce,
          scadenza: DateTime(2026, 11, 2),
          pagataIl: DateTime(2026, 11, 3, 9),
          pagataDa: 'u2',
        ),
      ],
    );
    attivita = FakeAttivitaRepository([
      Attivita(
        id: 'a1',
        titolo: 'Riparare il rubinetto',
        fattaIl: DateTime(2026, 11, 5, 18),
        fattaDa: 'u2',
        creataIl: DateTime(2026, 11, 1),
      ),
    ]);
    controller = StoricoController(
      spese: spese,
      attivita: attivita,
      oggi: () => DateTime(2026, 11, 28),
    );
    aperta = null;
  });

  Future<void> mostra(WidgetTester tester, {double scala = 1}) async {
    await controller.carica();
    await mostraNelKit(
      tester,
      StoricoPage(
        controller: controller,
        onApri: (v) => aperta = v,
        nomiMembri: const {'u2': 'Luca'},
      ),
      scala: scala,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('mostra le voci raggruppate per mese, con chi e quando', (
    tester,
  ) async {
    await mostra(tester);
    expect(find.text('Storico'), findsOneWidget);
    expect(find.text('Novembre 2026'), findsOneWidget);
    expect(find.text('Pagata il 3 nov da Luca'), findsOneWidget);
    expect(find.text('Fatta il 5 nov da Luca'), findsOneWidget);
  });

  testWidgets('la ricerca lascia solo le voci che corrispondono', (
    tester,
  ) async {
    await mostra(tester);
    await tester.enterText(find.byKey(const Key('storico-cerca')), 'rubinetto');
    await tester.pumpAndSettle();
    expect(find.text('Riparare il rubinetto'), findsOneWidget);
    expect(find.text('Bolletta luce'), findsNothing);
  });

  testWidgets('il chip "Attività" nasconde le spese', (tester) async {
    await mostra(tester);
    await tester.tap(find.widgetWithText(FilterChip, 'Attività'));
    await tester.pumpAndSettle();
    expect(find.text('Bolletta luce'), findsNothing);
    expect(find.text('Riparare il rubinetto'), findsOneWidget);
  });

  testWidgets('Luce + Attività → "Nessun risultato", poi "Togli i filtri"', (
    tester,
  ) async {
    await mostra(tester);
    await tester.enterText(find.byKey(const Key('storico-cerca')), 'xyz');
    await tester.tap(find.widgetWithText(FilterChip, 'Attività'));
    await tester.pumpAndSettle();
    final luce = find.widgetWithText(FilterChip, 'Luce');
    await tester.ensureVisible(luce);
    await tester.tap(luce);
    await tester.pumpAndSettle();
    expect(find.text('Nessun risultato'), findsOneWidget);
    await tester.tap(find.text('Togli i filtri'));
    await tester.pumpAndSettle();
    expect(find.text('Bolletta luce'), findsOneWidget);
    expect(find.text('Riparare il rubinetto'), findsOneWidget);
    expect(find.text('xyz'), findsNothing);
  });

  testWidgets('storico vuoto → messaggio', (tester) async {
    spese.spese.clear();
    attivita.lista.clear();
    await mostra(tester);
    expect(find.textContaining('Lo storico è vuoto'), findsOneWidget);
  });

  testWidgets('toccando una voce si apre', (tester) async {
    await mostra(tester);
    await tester.tap(find.text('Riparare il rubinetto'));
    expect(aperta, isA<VoceAttivita>());
    await tester.tap(find.text('Bolletta luce'));
    expect(aperta, isA<VoceSpesa>());
  });

  testWidgets('con il testo a 1,5× nessun overflow', (tester) async {
    comeUnTelefono(tester);
    await mostra(tester, scala: 1.5);
    expect(tester.takeException(), isNull);
  });
}
