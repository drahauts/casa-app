import 'package:casa/principale/schermata_principale.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../ui/aiuto.dart';

/// La lista verticale della Dashboard (c'è anche il carosello orizzontale).
final _listaVerticale = find
    .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
    .first;

void main() {
  setUpAll(preparaFormati);

  late ProviderContainer contenitore;
  late FakeSpeseRepository repo;
  late FakeAttivitaRepository attivita;
  late int aperturaAttivita;

  setUp(() async {
    aperturaAttivita = 0;
    repo = FakeSpeseRepository();
    attivita = FakeAttivitaRepository([
      attivitaDiProva('a', 'Riparare il rubinetto'),
    ]);
    contenitore = await casaCompletata(
      spese: repo,
      attivita: attivita,
      adesso: () => DateTime(2026, 11, 26, 10),
    );
  });

  Future<void> mostra(WidgetTester tester, {double scala = 1.0}) async {
    await mostraNelKit(
      tester,
      conContenitore(
        contenitore,
        SchermataPrincipale(homeId: 'h1', onAttivita: () => aperturaAttivita++),
      ),
      scala: scala,
    );

    await tester.pumpAndSettle();
  }

  Future<void> tocca(WidgetTester tester, SchedaCasa scheda) async {
    await tester.tap(find.byKey(ValueKey(scheda)));
    await tester.pumpAndSettle();
  }

  testWidgets('stato vuoto Spese: il pulsante apre il modulo esistente', (
    tester,
  ) async {
    await mostra(tester);
    await tocca(tester, SchedaCasa.spese);
    expect(find.byType(TextFormField), findsNothing);
    await tester.tap(find.text('Nuova spesa'));
    await tester.pumpAndSettle();
    expect(find.text('Nuova spesa'), findsOneWidget);
    expect(find.byType(TextFormField), findsWidgets);
  });

  testWidgets('la barra ha Home, Spese e Storico: Attività non c’è più', (
    tester,
  ) async {
    await mostra(tester);
    final barra = find.byType(BarraCasa);
    for (final etichetta in ['Home', 'Spese', 'Storico']) {
      expect(
        find.descendant(of: barra, matching: find.text(etichetta)),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(of: barra, matching: find.text('Attività')),
      findsNothing,
    );
  });

  testWidgets('si parte dalla Home con il saluto e si caricano le spese', (
    tester,
  ) async {
    await mostra(tester);

    expect(find.text('Bentornato,'), findsOneWidget);
    expect(find.text('Danila 👋'), findsOneWidget);
    expect(repo.daPagareChiamate, 1);
  });

  testWidgets('la scheda Storico mostra i suoi dati', (tester) async {
    await mostra(tester);

    await tocca(tester, SchedaCasa.storico);
    expect(find.text('Bentornato,'), findsNothing);
    expect(find.text('Cerca nello storico'), findsOneWidget);
    expect(find.textContaining('Lo storico è vuoto'), findsOneWidget);

    await tocca(tester, SchedaCasa.home);
    expect(find.text('Bentornato,'), findsOneWidget);
  });

  testWidgets('la scheda Spese mostra le spese; una riga apre il modulo', (
    tester,
  ) async {
    repo.spese.add(
      Spesa(
        id: 's1',
        titolo: 'Bolletta luce',
        importo: 84,
        categoria: CategoriaSpesa.luce,
        scadenza: DateTime(2026, 11, 28),
      ),
    );
    await mostra(tester);

    await tocca(tester, SchedaCasa.spese);
    expect(find.text('Per mese'), findsOneWidget);

    await tester.tap(find.text('Bolletta luce'));
    await tester.pumpAndSettle();

    expect(find.text('Modifica spesa'), findsOneWidget);
  });

  testWidgets('riquadro Luce → scheda Spese filtrata; ✕ toglie il filtro', (
    tester,
  ) async {
    repo.spese.addAll([
      Spesa(
        id: 's1',
        titolo: 'Bolletta luce',
        importo: 84,
        categoria: CategoriaSpesa.luce,
        scadenza: DateTime(2026, 11, 28),
      ),
      Spesa(
        id: 's2',
        titolo: 'Affitto',
        importo: 850,
        categoria: CategoriaSpesa.affitto,
        scadenza: DateTime(2026, 11, 27),
      ),
    ]);
    await mostra(tester);

    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is RiquadroCategoria && w.categoria == CategoriaSpesa.luce,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Per mese'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Luce'), findsOneWidget);
    expect(find.text('Affitto'), findsNothing);

    await tester.tap(find.byTooltip('Togli il filtro'));
    await tester.pumpAndSettle();
    expect(find.text('Affitto'), findsOneWidget);
  });

  testWidgets('Prossime scadenze apre Spese con filtro rimovibile', (
    tester,
  ) async {
    repo.spese.add(
      Spesa(
        id: 'prossima',
        titolo: 'Bolletta in scadenza',
        importo: 20,
        categoria: CategoriaSpesa.luce,
        scadenza: DateTime(2026, 11, 27),
      ),
    );
    await mostra(tester);
    await tester.scrollUntilVisible(
      find.byType(CardScadenze),
      150,
      scrollable: _listaVerticale,
    );
    await tester.drag(_listaVerticale, const Offset(0, -250));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CardScadenze));
    await tester.pumpAndSettle();
    expect(find.text('Per mese'), findsOneWidget);
    expect(
      find.widgetWithText(InputChip, 'Entro 7 giorni e scadute'),
      findsOneWidget,
    );
    final chip = tester.widget<InputChip>(
      find.widgetWithText(InputChip, 'Entro 7 giorni e scadute'),
    );
    chip.onDeleted!();
    await tester.pumpAndSettle();
    expect(find.text('Entro 7 giorni e scadute'), findsNothing);
  });

  testWidgets('"Vedi tutte" chiede di aprire il modulo Attività', (
    tester,
  ) async {
    attivita.lista
      ..clear()
      ..addAll([for (var i = 0; i < 5; i++) attivitaDiProva('a$i', 'Cosa $i')]);
    await mostra(tester);

    await tester.scrollUntilVisible(
      find.widgetWithText(TextButton, 'Vedi tutte'),
      200,
      scrollable: _listaVerticale,
    );
    // Il pulsante resta sopra la barra di navigazione.
    await tester.drag(_listaVerticale, const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(find.text('Cosa 3'), findsNothing);
    await tester.tap(find.widgetWithText(TextButton, 'Vedi tutte'));
    await tester.pumpAndSettle();

    // Il Wallet non mostra le attività: chiede al router di aprire il modulo.
    expect(aperturaAttivita, 1);
    expect(find.byKey(const Key('carosello-attivita')), findsNothing);
  });

  testWidgets('il + apre direttamente il modulo della nuova spesa', (
    tester,
  ) async {
    await mostra(tester);

    await tester.tap(find.byTooltip('Aggiungi'));
    await tester.pumpAndSettle();

    expect(find.text('Cosa vuoi aggiungere?'), findsNothing);
    expect(find.text('Nuova spesa'), findsOneWidget);
  });

  testWidgets('il Wallet non espone più il vecchio accesso al Profilo', (
    tester,
  ) async {
    await mostra(tester);
    expect(find.byTooltip('Impostazioni'), findsNothing);
    expect(find.text('Danila 👋'), findsOneWidget);
  });

  testWidgets('a 1,5× non va in overflow', (tester) async {
    comeUnTelefono(tester);
    await mostra(tester, scala: 1.5);

    expect(tester.takeException(), isNull);
  });

  testWidgets("un'attività fatta compare nello Storico", (tester) async {
    await mostra(tester);
    // L'attività si segna fatta dalla Dashboard.
    final casella = find.byKey(const Key('casella-attivita'));
    await tester.scrollUntilVisible(casella, 200, scrollable: _listaVerticale);
    // La casella resta sopra la barra, che galleggia sul contenuto.
    await tester.drag(_listaVerticale, const Offset(0, -200));
    await tester.pumpAndSettle();

    await tester.tap(casella);
    await tester.pumpAndSettle();
    // Nel test c'è un secondo Scaffold intorno (mostraNelKit): la SnackBar
    // finirebbe sopra la barra e il tocco su "Storico" premerebbe "Annulla".
    ScaffoldMessenger.of(tester.element(find.byType(SchermataPrincipale)))
        .removeCurrentSnackBar();
    await tester.pumpAndSettle();

    await tocca(tester, SchedaCasa.storico);
    expect(find.text('Riparare il rubinetto'), findsOneWidget);
    expect(find.textContaining('Fatta il'), findsOneWidget);
  });
}
