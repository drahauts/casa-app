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

  testWidgets('lista vuota → "Nessuna attività da fare" e Aggiungi', (
    tester,
  ) async {
    repo.lista.clear();
    await mostra(tester);
    expect(find.text('Nessuna attività da fare'), findsOneWidget);
    await tester.tap(find.text('Aggiungi attività'));
    expect(aggiungi, 1);
  });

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
