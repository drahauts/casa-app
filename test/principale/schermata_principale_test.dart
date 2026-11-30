import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/principale/schermata_principale.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../ui/aiuto.dart';

/// La lista verticale della Dashboard (c'è anche il carosello orizzontale).
final _listaVerticale = find
    .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
    .first;

void main() {
  setUpAll(preparaFormati);

  late OnboardingController onboarding;
  late FakeSpeseRepository repo;
  late FakeAttivitaRepository attivita;

  setUp(() async {
    onboarding = await onboardingCompletato();
    repo = FakeSpeseRepository();
    attivita = FakeAttivitaRepository([
      attivitaDiProva('a', 'Riparare il rubinetto'),
    ]);
  });

  Future<void> mostra(WidgetTester tester, {double scala = 1.0}) async {
    await mostraNelKit(
      tester,
      SchermataPrincipale(
        onboarding: onboarding,
        repository: repo,
        attivita: attivita,
        allegati: FakeAllegatiRepository(),
        sceglitore: FakeSceglitoreFile(),
        adesso: () => DateTime(2026, 11, 26, 10),
      ),
      scala: scala,
    );
    await tester.pumpAndSettle();
  }

  Future<void> tocca(WidgetTester tester, SchedaCasa scheda) async {
    await tester.tap(find.byKey(ValueKey(scheda)));
    await tester.pumpAndSettle();
  }

  for (final (scheda, etichetta) in [
    (SchedaCasa.spese, 'Nuova spesa'),
    (SchedaCasa.attivita, 'Nuova attività'),
  ]) {
    testWidgets('stato vuoto $scheda: il pulsante apre il modulo esistente', (
      tester,
    ) async {
      attivita.lista.clear();
      await mostra(tester);
      await tocca(tester, scheda);
      expect(find.byType(TextFormField), findsNothing);
      await tester.tap(find.text(etichetta));
      await tester.pumpAndSettle();
      expect(find.text(etichetta), findsOneWidget);
      expect(find.byType(TextFormField), findsWidgets);
    });
  }

  testWidgets('si parte dalla Home con il saluto e si caricano le spese', (
    tester,
  ) async {
    await mostra(tester);

    expect(find.text('Bentornato,'), findsOneWidget);
    expect(find.text('Danila 👋'), findsOneWidget);
    expect(repo.daPagareChiamate, 1);
  });

  testWidgets('le schede Attività e Storico mostrano i loro dati', (
    tester,
  ) async {
    await mostra(tester);

    await tocca(tester, SchedaCasa.attivita);
    expect(find.text('Riparare il rubinetto'), findsWidgets);
    expect(find.text('Bentornato,'), findsNothing);

    await tocca(tester, SchedaCasa.storico);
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

  testWidgets('+ → "Attività" apre il modulo della nuova attività', (
    tester,
  ) async {
    await mostra(tester);

    await tester.tap(find.byTooltip('Aggiungi'));
    await tester.pumpAndSettle();
    expect(find.text('Cosa vuoi aggiungere?'), findsOneWidget);

    await tester.tap(find.text('Attività').last);
    await tester.pumpAndSettle();

    expect(find.text('Cosa vuoi aggiungere?'), findsNothing);
    expect(find.text('Nuova attività'), findsOneWidget);
  });

  testWidgets('"Vedi tutte" apre Attività con il carousel', (tester) async {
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

    expect(find.text('Cosa 0'), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('carosello-attivita')),
      const Offset(-800, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Cosa 4'), findsOneWidget);
    expect(find.text('Bentornato,'), findsNothing);
  });

  testWidgets('+ → "Spesa" apre il modulo della nuova spesa', (tester) async {
    await mostra(tester);

    await tester.tap(find.byTooltip('Aggiungi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Spesa'));
    await tester.pumpAndSettle();

    expect(find.text('Nuova spesa'), findsOneWidget);
  });

  testWidgets('l\'ingranaggio apre le Impostazioni', (tester) async {
    await mostra(tester);

    await tester.tap(find.byTooltip('Impostazioni'));
    await tester.pumpAndSettle();

    expect(find.text('Codice invito: ABCD2345'), findsOneWidget);
  });

  testWidgets('a 1,5× non va in overflow', (tester) async {
    comeUnTelefono(tester);
    await mostra(tester, scala: 1.5);

    expect(tester.takeException(), isNull);
  });

  testWidgets("un'attività fatta compare nello Storico", (tester) async {
    await mostra(tester);
    await tocca(tester, SchedaCasa.attivita);
    final casella = find.byKey(const Key('casella-attivita')).last;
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
