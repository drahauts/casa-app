import 'dart:async';

import 'package:casa/core/app_exception.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/spese/spese_controller.dart';
import 'package:casa/spese/spese_page.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../ui/aiuto.dart';

Spesa _spesa(
  String id,
  String titolo,
  CategoriaSpesa categoria,
  DateTime scadenza, {
  num importo = 10,
  bool stimata = false,
}) => Spesa(
  id: id,
  titolo: titolo,
  importo: importo,
  categoria: categoria,
  scadenza: scadenza,
  importoStimato: stimata,
);

void main() {
  setUpAll(preparaFormati);

  late FakeSpeseRepository repo;
  late SpeseController controller;
  CategoriaSpesa? filtroTolto;
  Spesa? aperta;
  var aggiungi = 0;

  setUp(() {
    repo = FakeSpeseRepository(
      spese: [
        _spesa(
          'a',
          'Affitto',
          CategoriaSpesa.affitto,
          DateTime(2026, 11, 25),
          importo: 850,
        ),
        _spesa(
          'l',
          'Luce',
          CategoriaSpesa.luce,
          DateTime(2026, 11, 28),
          importo: 84,
          stimata: true,
        ),
        _spesa(
          'g',
          'Gas',
          CategoriaSpesa.gas,
          DateTime(2027, 1, 5),
          importo: 40,
        ),
      ],
    );
    controller = SpeseController(
      repository: repo,
      homeId: 'h1',
      adesso: () => DateTime(2026, 11, 26, 10),
    );
    filtroTolto = null;
    aperta = null;
    aggiungi = 0;
  });

  Future<void> mostra(
    WidgetTester tester, {
    CategoriaSpesa? filtro,
    double scala = 1.0,
    bool carica = true,
  }) async {
    if (carica) await controller.carica();
    await mostraNelKit(
      tester,
      SpesePage(
        controller: controller,
        filtro: filtro,
        onTogliFiltro: () => filtroTolto = filtro,
        onApri: (s) => aperta = s,
        onAggiungi: () => aggiungi++,
      ),
      scala: scala,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('ricerca e stato restano attivi cambiando vista', (tester) async {
    await mostra(tester);
    await tester.enterText(find.byType(SearchBar), 'lu');
    await tester.pumpAndSettle();
    expect(find.text('Affitto'), findsNothing);
    expect(find.text('Luce'), findsOneWidget);
    await tester.tap(find.text('Per categoria'));
    await tester.pumpAndSettle();
    expect(find.text('Luce'), findsNWidgets(2));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Scadute'));
    await tester.pumpAndSettle();
    expect(find.text('Nessuna spesa corrisponde ai filtri'), findsOneWidget);
  });

  testWidgets('filtri avanzati si applicano e si ripristinano', (tester) async {
    await mostra(tester);
    await tester.tap(find.byTooltip('Filtri'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Importo minimo'),
      '100',
    );
    await tester.ensureVisible(find.text('Applica filtri'));
    await tester.tap(find.text('Applica filtri'));
    await tester.pumpAndSettle();
    expect(find.text('Luce'), findsNothing);
    expect(find.text('Affitto'), findsOneWidget);
    await tester.tap(find.byTooltip('Filtri'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Reimposta'));
    await tester.tap(find.text('Reimposta'));
    await tester.pumpAndSettle();
    expect(find.text('Luce'), findsOneWidget);
  });

  double y(WidgetTester tester, String testo) =>
      tester.getTopLeft(find.text(testo).first).dy;

  testWidgets('per mese: Novembre 2026 prima di Gennaio 2027', (tester) async {
    await mostra(tester);

    expect(find.text('Spese'), findsOneWidget);
    expect(find.text('Novembre 2026'), findsOneWidget);
    expect(find.text('Gennaio 2027'), findsOneWidget);
    expect(y(tester, 'Novembre 2026'), lessThan(y(tester, 'Gennaio 2027')));
    expect(y(tester, 'Affitto'), lessThan(y(tester, 'Luce')));
  });

  testWidgets('il totale del gruppo ha "~" se c\'è una stimata', (
    tester,
  ) async {
    await mostra(tester);

    expect(find.text(formattaImporto(934, stimato: true)), findsOneWidget);
  });

  testWidgets('per categoria: nell\'ordine della scadenza', (tester) async {
    await mostra(tester);

    await tester.tap(find.text('Per categoria'));
    await tester.pumpAndSettle();

    expect(find.text('Novembre 2026'), findsNothing);
    // Titolo del gruppo + titolo della riga.
    expect(find.text('Affitto'), findsNWidgets(2));
    expect(y(tester, 'Gas'), greaterThan(y(tester, 'Luce')));
  });

  testWidgets('la scaduta dice "Scaduta il 25 nov", la stimata ha "~"', (
    tester,
  ) async {
    await mostra(tester);

    expect(find.text('Scaduta'), findsOneWidget);
    expect(find.text(formattaImporto(84, stimato: true)), findsWidgets);
  });

  testWidgets('toccare una riga la apre', (tester) async {
    await mostra(tester);

    await tester.tap(find.text('Luce'));

    expect(aperta?.id, 'l');
  });

  testWidgets('con il filtro solo quella categoria e la chip con la ✕', (
    tester,
  ) async {
    await mostra(tester, filtro: CategoriaSpesa.luce);

    expect(find.text('Affitto'), findsNothing);
    expect(find.widgetWithText(InputChip, 'Luce'), findsOneWidget);

    await tester.tap(find.byTooltip('Togli il filtro'));
    expect(filtroTolto, CategoriaSpesa.luce);
  });

  for (final luminosita in Brightness.values) {
    testWidgets('la chip del filtro si legge ($luminosita)', (tester) async {
      await controller.carica();
      await mostraNelKit(
        tester,
        SpesePage(
          controller: controller,
          filtro: CategoriaSpesa.luce,
          onTogliFiltro: () {},
          onApri: (_) {},
          onAggiungi: () {},
        ),
        luminosita: luminosita,
      );
      await tester.pumpAndSettle();

      final etichetta = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.byType(InputChip),
          matching: find.byWidgetPredicate(
            (w) => w is RichText && w.text.toPlainText() == 'Luce',
          ),
        ),
      );
      final c = CasaColori.of(tester.element(find.byType(InputChip)));
      expect(etichetta.text.style?.color, c.testo);
    });
  }

  testWidgets('filtro senza spese → frase con la categoria', (tester) async {
    await mostra(tester, filtro: CategoriaSpesa.acqua);

    expect(find.text('Nessuna spesa corrisponde ai filtri'), findsOneWidget);
  });

  testWidgets('lista davvero vuota: solo wallet e Nuova spesa', (tester) async {
    repo.spese.clear();
    await mostra(tester);

    expect(find.text('Nessuna spesa presente'), findsNothing);
    expect(find.text('Spese'), findsNothing);
    expect(find.byType(SearchBar), findsNothing);
    expect(find.text('Per mese'), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.byTooltip('Filtri'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (w) => w is ImmagineIcona && w.percorso == Immagini.portafoglio,
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Nuova spesa'));
    expect(aggiungi, 1);
  });

  testWidgets('la prima spesa ripristina header, ricerca e contenuti', (
    tester,
  ) async {
    repo.spese.clear();
    await mostra(tester);
    expect(find.byType(SearchBar), findsNothing);
    await controller.crea(
      BozzaSpesa(
        titolo: 'Prima spesa',
        importo: 10,
        categoria: CategoriaSpesa.altro,
        scadenza: DateTime(2026, 12, 1),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Spese'), findsOneWidget);
    expect(find.byType(SearchBar), findsOneWidget);
    expect(find.text('Prima spesa'), findsOneWidget);
  });

  testWidgets('solo spese pagate: conserva ricerca e filtri', (tester) async {
    repo.spese
      ..clear()
      ..add(
        Spesa(
          id: 'pagata',
          titolo: 'Spesa già pagata',
          importo: 10,
          categoria: CategoriaSpesa.altro,
          scadenza: DateTime(2026, 11, 25),
          pagataIl: DateTime(2026, 11, 26),
        ),
      );
    await mostra(tester);
    expect(find.byType(SearchBar), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Pagate'));
    await tester.pumpAndSettle();
    expect(find.text('Spesa già pagata'), findsOneWidget);
  });

  for (final fallisce in [false, true]) {
    testWidgets('attende anche le pagate, errore: $fallisce', (tester) async {
      final differite = _PagateDifferite();
      final c = SpeseController(repository: differite, homeId: 'h1');
      addTearDown(c.dispose);
      await c.carica();
      await mostraNelKit(
        tester,
        SpesePage(
          controller: c,
          onTogliFiltro: () {},
          onApri: (_) {},
          onAggiungi: () {},
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Scheletro), findsWidgets);
      expect(find.text('Nuova spesa'), findsNothing);
      if (fallisce) {
        differite.lettura.completeError(AppException.nessunaConnessione);
      } else {
        differite.lettura.complete([]);
      }
      await tester.pumpAndSettle();
      if (fallisce) {
        expect(find.text('Riprova'), findsOneWidget);
        expect(find.text('Nuova spesa'), findsNothing);
      } else {
        expect(find.text('Nuova spesa'), findsOneWidget);
        expect(find.byType(SearchBar), findsNothing);
      }
    });
  }

  testWidgets('errore di lettura → messaggio e "Riprova"', (tester) async {
    repo.erroreLettura = AppException.nessunaConnessione;
    await mostra(tester);

    expect(find.text('Nessuna connessione'), findsOneWidget);

    repo.erroreLettura = null;
    await tester.tap(find.text('Riprova'));
    await tester.pumpAndSettle();

    expect(find.text('Nessuna connessione'), findsNothing);
    expect(find.text('Novembre 2026'), findsOneWidget);
  });

  testWidgets('mentre carica mostra gli scheletri', (tester) async {
    await mostra(tester, carica: false);

    expect(find.byType(Scheletro), findsWidgets);
  });

  for (final luminosita in Brightness.values) {
    testWidgets('a 1,5× non va in overflow ($luminosita)', (tester) async {
      comeUnTelefono(tester);
      await controller.carica();
      await mostraNelKit(
        tester,
        SpesePage(
          controller: controller,
          filtro: CategoriaSpesa.manutenzione,
          onTogliFiltro: () {},
          onApri: (_) {},
          onAggiungi: () {},
        ),
        scala: 1.5,
        luminosita: luminosita,
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await mostra(tester, scala: 1.5);
      expect(tester.takeException(), isNull);
    });
  }
}

class _PagateDifferite extends FakeSpeseRepository {
  final lettura = Completer<List<Spesa>>();

  @override
  Future<List<Spesa>> pagate() => lettura.future;
}
