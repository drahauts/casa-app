import 'package:casa/core/app_exception.dart';
import 'package:casa/attivita/attivita_controller.dart';
import 'package:casa/dashboard/dashboard_page.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/spese/spese_controller.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../ui/aiuto.dart';

/// La lista verticale della Dashboard (c'è anche il carosello orizzontale).
final _listaVerticale = find
    .descendant(of: find.byType(ListView), matching: find.byType(Scrollable))
    .first;

/// Oggi è il 26/11/2026: l'affitto è scaduto, la luce (stimata) scade a fine
/// mese, il gas a dicembre.
List<Spesa> _spese() => [
  Spesa(
    id: 'a',
    titolo: 'Affitto novembre',
    importo: 850,
    categoria: CategoriaSpesa.affitto,
    scadenza: DateTime(2026, 11, 1),
  ),
  Spesa(
    id: 'l',
    titolo: 'Bolletta luce',
    importo: 84,
    categoria: CategoriaSpesa.luce,
    scadenza: DateTime(2026, 11, 28),
    importoStimato: true,
  ),
  Spesa(
    id: 'g',
    titolo: 'Acconto gas',
    importo: 40,
    categoria: CategoriaSpesa.gas,
    scadenza: DateTime(2026, 12, 5),
  ),
];

void main() {
  setUpAll(preparaFormati);

  late FakeSpeseRepository repo;
  late SpeseController controller;
  late FakeAttivitaRepository repoAttivita;
  late AttivitaController attivita;
  var vediAttivita = 0;
  CategoriaSpesa? categoria;
  Spesa? aperta;
  var vediSpese = 0;
  var impostazioni = 0;

  setUp(() {
    repo = FakeSpeseRepository(spese: _spese());
    controller = SpeseController(
      repository: repo,
      homeId: 'h1',
      adesso: () => DateTime(2026, 11, 26, 10),
    );
    repoAttivita = FakeAttivitaRepository([
      attivitaDiProva('a', 'Riparare il rubinetto'),
    ]);
    attivita = AttivitaController(
      repository: repoAttivita,
      allegati: FakeAllegatiRepository(),
    );
    vediAttivita = 0;
    categoria = null;
    aperta = null;
    vediSpese = 0;
    impostazioni = 0;
  });

  Future<void> mostra(
    WidgetTester tester, {
    bool carica = true,
    double scala = 1.0,
    Brightness luminosita = Brightness.dark,
  }) async {
    if (carica) {
      await controller.carica();
      await attivita.carica();
    }
    await mostraNelKit(
      tester,
      DashboardPage(
        nome: 'Danila',
        controller: controller,
        onImpostazioni: () => impostazioni++,
        onCategoria: (c) => categoria = c,
        onVediSpese: () => vediSpese++,
        onApri: (s) => aperta = s,
        attivita: attivita,
        onApriAttivita: (_) {},
        onVediAttivita: () => vediAttivita++,
      ),
      scala: scala,
      luminosita: luminosita,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('saluto e card del totale del mese', (tester) async {
    await mostra(tester);

    expect(find.text('Danila 👋'), findsOneWidget);
    expect(find.text('Da pagare a novembre'), findsOneWidget);
    expect(find.text(formattaImporto(934, stimato: true)), findsOneWidget);
    expect(find.text('1 scaduta'), findsOneWidget);
    expect(find.text('2 spese'), findsOneWidget);
    expect(find.text('1 stimata'), findsOneWidget);
  });

  testWidgets('riquadri solo per le categorie del mese senza conteggi', (
    tester,
  ) async {
    await mostra(tester);

    final riquadri = tester
        .widgetList<RiquadroCategoria>(find.byType(RiquadroCategoria))
        .map((r) => r.categoria);
    expect(riquadri, [CategoriaSpesa.affitto, CategoriaSpesa.luce]);
    expect(find.text('Scaduta'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(RiquadroCategoria),
        matching: find.textContaining('spes'),
      ),
      findsNothing,
    );
  });

  testWidgets('toccare un riquadro chiama onCategoria', (tester) async {
    await mostra(tester);

    await tester.tap(find.byType(RiquadroCategoria).last);

    expect(categoria, CategoriaSpesa.luce);
  });

  testWidgets('"In scadenza": al massimo 3 righe, prima la scaduta', (
    tester,
  ) async {
    repo.spese.add(
      Spesa(
        id: 'x',
        titolo: 'Internet',
        importo: 29.9,
        categoria: CategoriaSpesa.internet,
        scadenza: DateTime(2027, 1, 10),
      ),
    );
    await mostra(tester);
    await tester.scrollUntilVisible(
      find.text('Da fare'),
      200,
      scrollable: _listaVerticale,
    );

    expect(find.byType(RigaSpesa), findsNWidgets(3));
    expect(find.text('Internet'), findsNothing);
    expect(find.text('Scaduta il 1 nov'), findsOneWidget);
    final righe = tester.widgetList<RigaSpesa>(find.byType(RigaSpesa));
    expect(righe.first.titolo, 'Affitto novembre');
  });

  testWidgets('"Vedi tutte" e il tocco su una riga', (tester) async {
    await mostra(tester);
    await tester.scrollUntilVisible(
      find.text('Da fare'),
      200,
      scrollable: _listaVerticale,
    );

    await tester.tap(find.text('Vedi tutte'));
    await tester.tap(find.text('Bolletta luce'));

    expect(vediSpese, 1);
    expect(aperta?.id, 'l');
  });

  testWidgets('l\'ingranaggio chiama onImpostazioni', (tester) async {
    await mostra(tester);

    await tester.tap(find.byTooltip('Impostazioni'));

    expect(impostazioni, 1);
  });

  testWidgets('"Da fare" mostra al massimo 3 attività e "{n} ›"', (
    tester,
  ) async {
    repoAttivita.lista
      ..clear()
      ..addAll([for (var i = 0; i < 5; i++) attivitaDiProva('a$i', 'Cosa $i')]);
    await mostra(tester);
    await tester.scrollUntilVisible(
      find.widgetWithText(TextButton, '5'),
      200,
      scrollable: _listaVerticale,
    );

    expect(find.text('Da fare'), findsOneWidget);
    expect(find.byType(RigaAttivita), findsNWidgets(3));
    await tester.tap(find.widgetWithText(TextButton, '5'));
    expect(vediAttivita, 1);
  });

  testWidgets('"Da fare" vuoto → "Niente da fare"', (tester) async {
    repoAttivita.lista.clear();
    await mostra(tester);
    await tester.scrollUntilVisible(
      find.text('Niente da fare'),
      200,
      scrollable: _listaVerticale,
    );

    expect(find.widgetWithText(TextButton, '0'), findsNothing);
  });

  testWidgets('la casella nella Dashboard segna fatta, "Annulla" la rimette', (
    tester,
  ) async {
    await mostra(tester);
    final casella = find.byKey(const Key('casella-attivita'));
    await tester.scrollUntilVisible(casella, 200, scrollable: _listaVerticale);
    await tester.ensureVisible(casella);
    await tester.pumpAndSettle();
    await tester.tap(casella);
    await tester.pumpAndSettle();

    expect(find.text('Riparare il rubinetto'), findsNothing);
    expect(find.text('Attività fatta'), findsOneWidget);
    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();
    expect(find.text('Riparare il rubinetto'), findsOneWidget);
  });

  testWidgets('nessuna spesa → "0,00 €" e "Tutto pagato 🎉"', (tester) async {
    repo.spese.clear();
    await mostra(tester);

    expect(find.text(formattaImporto(0)), findsOneWidget);
    expect(find.text('Tutto pagato 🎉'), findsOneWidget);
    expect(find.byType(RiquadroCategoria), findsNothing);
    expect(find.text('Nessuna spesa in scadenza'), findsOneWidget);
  });

  testWidgets('mentre carica mostra gli scheletri', (tester) async {
    await mostra(tester, carica: false);

    expect(find.byType(Scheletro), findsWidgets);
    expect(find.byType(CardTotale), findsNothing);
  });

  testWidgets('errore → "Riprova", e con la rete tornata si vede il totale', (
    tester,
  ) async {
    repo.erroreLettura = AppException.nessunaConnessione;
    await mostra(tester);

    expect(find.text('Nessuna connessione'), findsOneWidget);
    expect(find.byType(CardTotale), findsNothing);

    repo.erroreLettura = null;
    await tester.tap(find.text('Riprova'));
    await tester.pumpAndSettle();

    expect(find.text(formattaImporto(934, stimato: true)), findsOneWidget);
  });

  for (final luminosita in Brightness.values) {
    testWidgets('a 1,5× non va in overflow ($luminosita)', (tester) async {
      comeUnTelefono(tester);
      await mostra(tester, scala: 1.5, luminosita: luminosita);

      expect(tester.takeException(), isNull);
    });
  }
}
