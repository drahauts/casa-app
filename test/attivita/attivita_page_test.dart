import 'dart:async';

import 'package:casa/attivita/attivita.dart';
import 'package:casa/attivita/attivita_controller.dart';
import 'package:casa/attivita/attivita_page.dart';
import 'package:casa/core/app_exception.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../ui/aiuto.dart';

void main() {
  setUpAll(preparaFormati);

  late FakeAttivitaRepository repo;
  late AttivitaController controller;
  Attivita? aperta;
  var aggiungi = 0;

  setUp(() {
    repo = FakeAttivitaRepository([
      attivitaDiProva('a', 'Riparare il rubinetto'),
      attivitaDiProva('b', 'Cambiare la lampadina'),
    ]);
    controller = AttivitaController(
      repository: repo,
      allegati: FakeAllegatiRepository(),
    );
    aperta = null;
    aggiungi = 0;
  });

  Future<void> mostra(
    WidgetTester tester, {
    bool carica = true,
    double scala = 1,
  }) async {
    if (carica) await controller.carica();
    await mostraNelKit(
      tester,
      AttivitaPage(
        controller: controller,
        onApri: (a) => aperta = a,
        onAggiungi: () => aggiungi++,
      ),
      scala: scala,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('mostra le attività aperte; un tocco apre il dettaglio', (
    tester,
  ) async {
    await mostra(tester);
    expect(find.text('Attività'), findsOneWidget);
    expect(find.text('Riparare il rubinetto'), findsOneWidget);
    await tester.tap(find.text('Cambiare la lampadina'));
    expect(aperta?.id, 'b');
  });

  testWidgets('in caricamento mostra i riquadri fantasma', (tester) async {
    await mostra(tester, carica: false);
    expect(find.byType(Scheletro), findsNWidgets(3));
  });

  testWidgets('lista davvero vuota: solo calendario e Nuova attività', (
    tester,
  ) async {
    repo.lista.clear();
    await mostra(tester);
    expect(find.text('Nessuna attività da fare'), findsNothing);
    expect(find.text('Attività'), findsNothing);
    expect(find.byType(SearchBar), findsNothing);
    expect(find.byType(SegmentedButton<bool>), findsNothing);
    expect(find.byType(ChoiceChip), findsNothing);
    expect(find.byTooltip('Filtri attività'), findsNothing);
    expect(
      find.byWidgetPredicate(
        (w) => w is ImmagineIcona && w.percorso == Immagini.calendario,
      ),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Nuova attività'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nuova attività'));
    expect(aggiungi, 1);
  });

  testWidgets('la prima attività ripristina header, ricerca e contenuti', (
    tester,
  ) async {
    repo.lista.clear();
    await mostra(tester);
    expect(find.byType(SearchBar), findsNothing);
    await controller.salva(titolo: 'Prima attività');
    await tester.pumpAndSettle();
    expect(find.text('Attività'), findsOneWidget);
    expect(find.byType(SearchBar), findsOneWidget);
    expect(find.text('Prima attività'), findsOneWidget);
  });

  testWidgets('solo completate: conserva schede e ricerca', (tester) async {
    repo.lista
      ..clear()
      ..add(
        Attivita(
          id: 'fatta',
          titolo: 'Già completata',
          fattaIl: DateTime(2026, 11, 29),
          creataIl: DateTime(2026, 11, 28),
        ),
      );
    await mostra(tester);
    expect(find.byType(SearchBar), findsOneWidget);
    await tester.tap(find.widgetWithText(SegmentedButton<bool>, 'Completate'));
    await tester.pumpAndSettle();
    expect(find.text('Già completata'), findsOneWidget);
  });

  for (final fallisce in [false, true]) {
    testWidgets('attende anche le completate, errore: $fallisce', (
      tester,
    ) async {
      final differite = _CompletateDifferite();
      final c = AttivitaController(
        repository: differite,
        allegati: FakeAllegatiRepository(),
      );
      addTearDown(c.dispose);
      await c.carica();
      await mostraNelKit(
        tester,
        AttivitaPage(controller: c, onApri: (_) {}, onAggiungi: () {}),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Scheletro), findsWidgets);
      expect(find.text('Nuova attività'), findsNothing);
      if (fallisce) {
        differite.lettura.completeError(AppException.nessunaConnessione);
      } else {
        differite.lettura.complete([]);
      }
      await tester.pumpAndSettle();
      if (fallisce) {
        expect(find.text('Nessuna connessione'), findsOneWidget);
        expect(find.text('Riprova'), findsOneWidget);
        expect(find.text('Nuova attività'), findsNothing);
      } else {
        expect(find.text('Nuova attività'), findsOneWidget);
        expect(find.byType(SearchBar), findsNothing);
      }
    });
  }

  testWidgets('errore senza dati → messaggio e Riprova, senza stato vuoto', (
    tester,
  ) async {
    repo.errore = AppException.nessunaConnessione;
    await mostra(tester);
    expect(find.text('Nessuna connessione'), findsOneWidget);
    expect(find.text('Nessuna attività da fare'), findsNothing);
    repo.errore = null;
    await tester.tap(find.text('Riprova'));
    await tester.pumpAndSettle();
    expect(find.text('Riparare il rubinetto'), findsOneWidget);
  });

  testWidgets('la casella la segna fatta; "Annulla" la rimette', (
    tester,
  ) async {
    await mostra(tester);
    await tester.tap(find.byKey(const Key('casella-attivita')).first);
    await tester.pumpAndSettle();
    expect(find.text('Riparare il rubinetto'), findsNothing);
    expect(find.text('Attività fatta'), findsOneWidget);
    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();
    expect(find.text('Riparare il rubinetto'), findsOneWidget);
    expect(repo.lista.firstWhere((a) => a.id == 'a').fatta, isFalse);
  });

  testWidgets('titoli lunghi con il testo a 1,5× senza overflow', (
    tester,
  ) async {
    repo.lista.add(
      attivitaDiProva(
        'c',
        'Chiamare il tecnico della caldaia per la revisione annuale obbligatoria',
        scadenza: DateTime(2026, 12, 10),
      ),
    );
    await mostra(tester, scala: 1.5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ricerca, schede e filtri avanzati mantengono le selezioni', (
    tester,
  ) async {
    await mostra(tester);
    await tester.enterText(find.byType(SearchBar), 'rubinetto');
    await tester.pumpAndSettle();
    expect(find.text('Cambiare la lampadina'), findsNothing);
    await tester.tap(find.byKey(const Key('casella-attivita')).first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(SegmentedButton<bool>, 'Completate'));
    await tester.pumpAndSettle();
    expect(find.text('Riparare il rubinetto'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
    await tester.tap(find.byTooltip('Filtri attività'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<PrioritaAttivita>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Alta').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Applica filtri'));
    await tester.tap(find.text('Applica filtri'));
    await tester.pumpAndSettle();
    expect(find.text('Nessuna attività corrisponde ai filtri'), findsOneWidget);
    await tester.ensureVisible(find.text('Reimposta filtri'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reimposta filtri'));
    await tester.pumpAndSettle();
    expect(find.text('Riparare il rubinetto'), findsOneWidget);
    expect(
      tester.widget<SearchBar>(find.byType(SearchBar)).controller!.text,
      isEmpty,
    );
  });

  testWidgets(
    'ultima attività nella seconda pagina: completa e torna a pagina valida',
    (tester) async {
      repo.lista
        ..clear()
        ..addAll([
          for (var i = 0; i < 4; i++) attivitaDiProva('a$i', 'Cosa $i'),
        ]);
      await mostra(tester);
      await tester.drag(find.byType(PageView), const Offset(-800, 0));
      await tester.pumpAndSettle();
      expect(find.text('Cosa 3'), findsOneWidget);
      await tester.tap(find.byKey(const Key('casella-attivita')).last);
      await tester.pumpAndSettle();
      expect(find.text('Cosa 3'), findsNothing);
      expect(find.byType(IndicatorePassi), findsNothing);
      expect(find.text('Cosa 0'), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(aperta, isNull);
    },
  );

  testWidgets('Completate vuota e ricerca senza risultati sono distinguibili', (
    tester,
  ) async {
    await mostra(tester);
    await tester.tap(find.widgetWithText(SegmentedButton<bool>, 'Completate'));
    await tester.pumpAndSettle();
    expect(find.text('Nessuna attività completata'), findsOneWidget);
    await tester.enterText(find.byType(SearchBar), 'inesistente');
    await tester.pumpAndSettle();
    expect(find.text('Nessuna attività corrisponde ai filtri'), findsOneWidget);
    expect(find.text('Nuova attività'), findsNothing);
  });

  testWidgets('due caselle di fila: niente messaggio vuoto', (tester) async {
    await mostra(tester);
    repo.attesa = Completer<void>();
    final caselle = find.byKey(const Key('casella-attivita'));
    await tester.tap(caselle.at(0));
    await tester.pump();
    await tester.tap(caselle.at(0)); // la seconda riga, ora prima
    await tester.pump();
    final vuote = find.byWidgetPredicate(
      (w) =>
          w is SnackBar && w.content is Text && (w.content as Text).data == '',
    );
    expect(vuote, findsNothing);
    repo.attesa!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Attività fatta'), findsOneWidget);
  });

  testWidgets('se "Annulla" fallisce lo dice', (tester) async {
    await mostra(tester);
    await tester.tap(find.byKey(const Key('casella-attivita')).first);
    await tester.pumpAndSettle();
    repo.errore = AppException.nessunaConnessione;
    await tester.tap(find.text('Annulla'));
    await tester.pumpAndSettle();
    expect(find.text('Nessuna connessione'), findsOneWidget);
  });
}

class _CompletateDifferite extends FakeAttivitaRepository {
  _CompletateDifferite() : super([]);
  final lettura = Completer<List<Attivita>>();

  @override
  Future<List<Attivita>> fatte() => lettura.future;
}
