import 'dart:async';

import 'package:casa/core/app_exception.dart';
import 'package:casa/spese/modifica_spesa_page.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/spese/spese_controller.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../ui/aiuto.dart';

final _luce = Spesa(
  id: 's1',
  titolo: 'Bolletta luce',
  importo: 84.5,
  categoria: CategoriaSpesa.luce,
  scadenza: DateTime(2026, 11, 28),
  importoVariabile: true,
  note: 'Contatore 2',
);

void main() {
  setUpAll(preparaFormati);

  late FakeSpeseRepository repo;
  late SpeseController controller;

  setUp(() async {
    repo = FakeSpeseRepository(spese: [_luce]);
    controller = SpeseController(
      repository: repo,
      homeId: 'h1',
      adesso: () => DateTime(2026, 11, 26, 10),
    );
    await controller.carica();
  });

  /// Una schermata con il pulsante "Apri", che apre il modulo: così si vede
  /// anche quello che succede dopo la chiusura (le SnackBar).
  Future<void> apri(
    WidgetTester tester, {
    Spesa? spesa,
    double scala = 1.0,
  }) async {
    await mostraNelKit(
      tester,
      Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ModificaSpesaPage(controller: controller, spesa: spesa),
              ),
            ),
            child: const Text('Apri'),
          ),
        ),
      ),
      scala: scala,
    );
    await tester.tap(find.text('Apri'));
    await tester.pumpAndSettle();
  }

  Future<void> scrivi(WidgetTester tester, String etichetta, String testo) =>
      tester.enterText(find.widgetWithText(TextFormField, etichetta), testo);

  Future<void> salva(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Salva'));
    await tester.tap(find.text('Salva'));
    await tester.pumpAndSettle();
  }

  Future<void> compilaLuce(WidgetTester tester) async {
    await scrivi(tester, 'Titolo', 'Bolletta gas');
    await scrivi(tester, 'Importo', '84,50');
    await tester.ensureVisible(find.text('Gas'));
    await tester.tap(find.text('Gas'));
    await tester.pump();
  }

  group('nuova spesa', () {
    testWidgets('titolo "Nuova spesa" e scadenza di oggi', (tester) async {
      await apri(tester);

      expect(find.text('Nuova spesa'), findsOneWidget);
      expect(find.text('26 novembre 2026'), findsOneWidget);
      expect(find.text('Segna come pagata'), findsNothing);
      expect(find.byTooltip('Elimina'), findsNothing);
    });

    testWidgets('modulo vuoto → tre errori e nessuna chiamata', (tester) async {
      await apri(tester);

      await salva(tester);

      expect(find.text('Inserisci il titolo'), findsOneWidget);
      expect(find.text('Inserisci un importo valido'), findsOneWidget);
      expect(find.text('Scegli una categoria'), findsOneWidget);
      expect(repo.creaChiamate, 0);
    });

    testWidgets('dati validi → crea, chiude e "Spesa salvata"', (tester) async {
      await apri(tester);
      await compilaLuce(tester);

      await salva(tester);

      expect(repo.creaChiamate, 1);
      final bozza = repo.ultimaBozza!;
      expect(bozza.titolo, 'Bolletta gas');
      expect(bozza.importo, 84.5);
      expect(bozza.categoria, CategoriaSpesa.gas);
      expect(bozza.scadenza, DateTime(2026, 11, 26));
      expect(bozza.importoVariabile, isFalse);
      expect(find.byType(ModificaSpesaPage), findsNothing);
      expect(find.text('Spesa salvata'), findsOneWidget);
    });

    testWidgets('lo switch "Importo variabile" finisce nella bozza', (
      tester,
    ) async {
      await apri(tester);
      await compilaLuce(tester);
      await tester.ensureVisible(find.text('Importo variabile'));
      await tester.tap(find.text('Importo variabile'));
      await tester.pump();

      await salva(tester);

      expect(repo.ultimaBozza!.importoVariabile, isTrue);
    });

    testWidgets('doppio tocco veloce su "Salva" → una sola chiamata', (
      tester,
    ) async {
      final attesa = Completer<void>();
      repo.attesa = attesa;
      await apri(tester);
      await compilaLuce(tester);
      await tester.ensureVisible(find.text('Salva'));

      await tester.tap(find.text('Salva'));
      await tester.pump();
      await tester.tap(find.byType(FilledButton), warnIfMissed: false);
      await tester.pump();
      attesa.complete();
      await tester.pumpAndSettle();

      expect(repo.creaChiamate, 1);
    });

    testWidgets('senza rete resta aperta con i dati e il messaggio', (
      tester,
    ) async {
      repo.errore = AppException.nessunaConnessione;
      await apri(tester);
      await compilaLuce(tester);

      await salva(tester);

      expect(find.byType(ModificaSpesaPage), findsOneWidget);
      expect(find.text('Nessuna connessione'), findsOneWidget);
      expect(find.text('Bolletta gas'), findsOneWidget);
    });
  });

  group('modifica', () {
    testWidgets('i campi sono già compilati', (tester) async {
      await apri(tester, spesa: _luce);

      expect(find.text('Modifica spesa'), findsOneWidget);
      expect(find.text('Bolletta luce'), findsOneWidget);
      expect(find.text('84,50'), findsOneWidget);
      expect(find.text('28 novembre 2026'), findsOneWidget);
      expect(find.text('Contatore 2'), findsOneWidget);
    });

    testWidgets('cambiare il titolo e salvare → modifica', (tester) async {
      await apri(tester, spesa: _luce);
      await scrivi(tester, 'Titolo', 'Luce di novembre');

      await salva(tester);

      expect(repo.modificaChiamate, 1);
      expect(repo.ultimaBozza!.titolo, 'Luce di novembre');
      expect(repo.ultimaBozza!.importoVariabile, isTrue);
      expect(find.text('Spesa salvata'), findsOneWidget);
    });

    testWidgets('"Segna come pagata" → "Spesa pagata" e "Annulla" la rimette', (
      tester,
    ) async {
      await apri(tester, spesa: _luce);

      await tester.ensureVisible(find.text('Segna come pagata'));
      await tester.tap(find.text('Segna come pagata'));
      await tester.pumpAndSettle();

      expect(repo.segnaPagataChiamate, 1);
      expect(find.byType(ModificaSpesaPage), findsNothing);
      expect(find.text('Spesa pagata'), findsOneWidget);
      expect(controller.spese, isEmpty);

      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();
      expect(find.text('Annullare il pagamento?'), findsOneWidget);

      await tester.tap(find.text('Annulla pagamento'));
      await tester.pumpAndSettle();

      expect(repo.annullaPagataChiamate, 1);
      expect(controller.spese.map((s) => s.id), ['s1']);
    });

    testWidgets('"Annulla" nel dialogo del pagamento non cambia niente', (
      tester,
    ) async {
      await apri(tester, spesa: _luce);
      await tester.ensureVisible(find.text('Segna come pagata'));
      await tester.tap(find.text('Segna come pagata'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      // Nel dialogo: "Annulla" (testo) chiude senza fare niente.
      await tester.tap(find.widgetWithText(TextButton, 'Annulla'));
      await tester.pumpAndSettle();

      expect(repo.annullaPagataChiamate, 0);
    });

    testWidgets('cestino → "Elimina" cancella e chiude', (tester) async {
      await apri(tester, spesa: _luce);

      await tester.tap(find.byTooltip('Elimina'));
      await tester.pumpAndSettle();
      expect(find.text('Eliminare la spesa?'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Elimina'));
      await tester.pumpAndSettle();

      expect(repo.eliminaChiamate, 1);
      expect(find.byType(ModificaSpesaPage), findsNothing);
      expect(find.text('Spesa eliminata'), findsOneWidget);
    });

    testWidgets('cestino → "Annulla" non cancella', (tester) async {
      await apri(tester, spesa: _luce);

      await tester.tap(find.byTooltip('Elimina'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Annulla'));
      await tester.pumpAndSettle();

      expect(repo.eliminaChiamate, 0);
      expect(find.byType(ModificaSpesaPage), findsOneWidget);
    });
  });

  testWidgets('"Spesa pagata" sparisce da sola e non blocca le altre', (
    tester,
  ) async {
    await apri(tester, spesa: _luce);
    await tester.ensureVisible(find.text('Segna come pagata'));
    await tester.tap(find.text('Segna come pagata'));
    await tester.pumpAndSettle();
    expect(find.text('Spesa pagata'), findsOneWidget);

    await tester.pump(const Duration(seconds: 30));
    await tester.pumpAndSettle();

    expect(find.text('Spesa pagata'), findsNothing);
  });

  testWidgets(
    '"Indietro" durante il salvataggio non chiude la schermata sotto',
    (tester) async {
      final attesa = Completer<void>();
      repo.attesa = attesa;
      await apri(tester);
      await compilaLuce(tester);
      await tester.ensureVisible(find.text('Salva'));
      await tester.tap(find.text('Salva'));
      await tester.pump();

      final navigatore = tester.state<NavigatorState>(find.byType(Navigator));
      await navigatore.maybePop();
      await tester.pump(const Duration(milliseconds: 50));
      attesa.complete();
      await tester.pumpAndSettle();

      expect(repo.creaChiamate, 1);
      expect(find.text('Apri'), findsOneWidget);
      expect(find.text('Spesa salvata'), findsOneWidget);
    },
  );

  testWidgets('a 1,5× non va in overflow', (tester) async {
    comeUnTelefono(tester);
    await apri(tester, spesa: _luce, scala: 1.5);

    expect(tester.takeException(), isNull);
  });
}
