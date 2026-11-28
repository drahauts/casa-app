import 'dart:async';
import 'dart:typed_data';

import 'package:casa/allegati/file_scelto.dart';
import 'package:casa/attivita/attivita.dart';
import 'package:casa/attivita/attivita_controller.dart';
import 'package:casa/attivita/attivita_form_page.dart';
import 'package:casa/core/app_exception.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../ui/aiuto.dart';

void main() {
  setUpAll(preparaFormati);

  late FakeAttivitaRepository repo;
  late FakeAllegatiRepository allegati;
  late AttivitaController controller;
  late FakeSceglitoreFile sceglitore;
  late FakeSpeseRepository spese;
  late List<({Spesa? spesa, Attivita? attivitaIniziale})> speseAperte;

  setUp(() {
    spese = FakeSpeseRepository();
    speseAperte = [];
    repo = FakeAttivitaRepository([]);
    allegati = FakeAllegatiRepository();
    controller = AttivitaController(repository: repo, allegati: allegati);
    sceglitore = FakeSceglitoreFile(
      file: FileScelto.daFile(
        byte: Uint8List.fromList([1]),
        nome: 'fattura.pdf',
      ),
    );
  });

  /// Una schermata con "apri" che spinge il modulo, per vedere se si chiude.
  Future<void> monta(
    WidgetTester tester, {
    Attivita? attivita,
    double scala = 1,
  }) async {
    await mostraNelKit(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => AttivitaFormPage(
                controller: controller,
                allegati: allegati,
                sceglitore: sceglitore,
                attivita: attivita,
                nomiMembri: const {'u2': 'Luca'},
                spese: spese,
                apriSpesa: ({spesa, attivitaIniziale}) async => speseAperte.add(
                  (spesa: spesa, attivitaIniziale: attivitaIniziale),
                ),
              ),
            ),
          ),
          child: const Text('apri'),
        ),
      ),
      scala: scala,
    );
    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();
  }

  Future<void> tocca(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('titolo vuoto: messaggio e niente salvataggio', (tester) async {
    await monta(tester);
    expect(find.text('Nuova attività'), findsOneWidget);
    await tocca(tester, find.byKey(const Key('attivita-salva')));
    expect(find.text("Inserisci il titolo dell'attività"), findsOneWidget);
    expect(repo.salvaChiamate, 0);
  });

  testWidgets('salva il titolo pulito e la scadenza, una volta sola', (
    tester,
  ) async {
    repo.attesa = Completer<void>();
    await monta(tester);
    await tester.enterText(
      find.byKey(const Key('attivita-titolo')),
      '  Riparare il rubinetto ',
    );
    await tocca(tester, find.text('Nessuna'));
    await tester.tap(find.text('1'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    final salva = find.byKey(const Key('attivita-salva'));
    await tester.ensureVisible(salva);
    await tester.tap(salva);
    await tester.pump();
    await tester.tap(salva, warnIfMissed: false);
    repo.attesa!.complete();
    await tester.pumpAndSettle();
    expect(repo.salvaChiamate, 1);
    final salvata = repo.lista.single;
    expect(salvata.titolo, 'Riparare il rubinetto');
    expect(salvata.scadenza?.day, 1);
    expect(find.text('apri'), findsOneWidget);
    expect(find.text('Attività salvata'), findsOneWidget);
  });

  testWidgets('un PDF in attesa si carica sulla nuova attività', (
    tester,
  ) async {
    await monta(tester);
    await tester.enterText(find.byKey(const Key('attivita-titolo')), 'Caldaia');
    await tocca(tester, find.bySemanticsLabel('Aggiungi allegato'));
    await tocca(tester, find.text('Scegli un PDF'));
    expect(allegati.chiamateCarica, 0);
    await tocca(tester, find.byKey(const Key('attivita-salva')));
    expect(allegati.chiamateCarica, 1);
    expect(allegati.lista.single.nomeFile, 'fattura.pdf');
  });

  testWidgets(
    'allegato non caricato: resta aperta in modifica e riprova solo quello',
    (tester) async {
      allegati.fallisciAlla = 1;
      await monta(tester);
      await tester.enterText(
        find.byKey(const Key('attivita-titolo')),
        'Caldaia',
      );
      await tocca(tester, find.bySemanticsLabel('Aggiungi allegato'));
      await tocca(tester, find.text('Scegli un PDF'));
      await tocca(tester, find.byKey(const Key('attivita-salva')));
      expect(find.text('Attività'), findsOneWidget);
      expect(find.text('Nessuna connessione'), findsOneWidget);
      expect(repo.lista, hasLength(1));
      allegati.fallisciAlla = null;
      await tocca(tester, find.byKey(const Key('attivita-salva')));
      expect(allegati.chiamateCarica, 2);
      expect(allegati.lista, hasLength(1));
      expect(repo.lista, hasLength(1));
      expect(find.text('apri'), findsOneWidget);
    },
  );

  testWidgets('modifica: campi compilati e "Segna come fatta"', (tester) async {
    final a = attivitaDiProva('a', 'Rubinetto');
    repo.lista.add(a);
    await monta(tester, attivita: a);
    expect(find.text('Attività'), findsOneWidget);
    expect(find.text('Rubinetto'), findsOneWidget);
    await tocca(tester, find.text('Segna come fatta'));
    expect(repo.segnaChiamate, 1);
    expect(repo.lista.single.fatta, isTrue);
  });

  testWidgets('un\'attività fatta mostra chi l\'ha fatta e si può riaprire', (
    tester,
  ) async {
    final a = Attivita(
      id: 'a',
      titolo: 'Rubinetto',
      fattaIl: DateTime(2026, 11, 3, 10),
      fattaDa: 'u2',
      creataIl: DateTime(2026, 11, 1),
    );
    repo.lista.add(a);
    await monta(tester, attivita: a);
    expect(find.text('Fatta il 3 novembre 2026 da Luca'), findsOneWidget);
    await tocca(tester, find.text('Segna come da fare'));
    expect(repo.lista.single.fatta, isFalse);
  });

  testWidgets('il cestino chiede conferma ed elimina con gli allegati', (
    tester,
  ) async {
    final a = attivitaDiProva('a', 'Rubinetto');
    repo.lista.add(a);
    await monta(tester, attivita: a);
    await tocca(tester, find.byTooltip('Elimina attività'));
    expect(find.text("Eliminare l'attività?"), findsOneWidget);
    expect(
      find.text('Verranno eliminati anche i suoi allegati.'),
      findsOneWidget,
    );
    await tocca(tester, find.widgetWithText(FilledButton, 'Elimina'));
    expect(allegati.eliminaConId, 'a');
    expect(repo.lista, isEmpty);
    expect(find.text('Attività eliminata'), findsOneWidget);
  });

  testWidgets('un errore del salvataggio resta sulla pagina', (tester) async {
    repo.errore = AppException.nessunaConnessione;
    await monta(tester);
    await tester.enterText(find.byKey(const Key('attivita-titolo')), 'Caldaia');
    await tocca(tester, find.byKey(const Key('attivita-salva')));
    expect(find.text('Nessuna connessione'), findsOneWidget);
    expect(find.text('Nuova attività'), findsOneWidget);
  });

  testWidgets('con il testo a 1,5× nessun overflow', (tester) async {
    final a = Attivita(
      id: 'a',
      titolo: 'Un titolo piuttosto lungo per vedere come va a capo',
      descrizione: 'Una descrizione',
      scadenza: DateTime(2026, 12, 1),
      creataIl: DateTime(2026, 11, 1),
    );
    await monta(tester, attivita: a, scala: 1.5);
    expect(tester.takeException(), isNull);
  });

  testWidgets('mostra le spese collegate e le apre', (tester) async {
    final a = attivitaDiProva('a', 'Rubinetto');
    repo.lista.add(a);
    spese.spese.add(
      Spesa(
        id: 's1',
        titolo: 'Idraulico',
        importo: 120,
        categoria: CategoriaSpesa.manutenzione,
        scadenza: DateTime(2026, 12, 5),
        attivitaId: 'a',
      ),
    );
    await monta(tester, attivita: a);
    final riga = find.text('Idraulico · ${formattaImporto(120)}');
    expect(riga, findsOneWidget);
    await tocca(tester, riga);
    expect(speseAperte.single.spesa?.id, 's1');
  });

  testWidgets("Aggiungi spesa collegata apre la spesa con l'attività", (
    tester,
  ) async {
    final a = attivitaDiProva('a', 'Rubinetto');
    repo.lista.add(a);
    await monta(tester, attivita: a);
    await tocca(tester, find.text('Aggiungi spesa collegata'));
    expect(speseAperte.single.spesa, isNull);
    expect(speseAperte.single.attivitaIniziale?.id, 'a');
  });

  testWidgets('una nuova attività non mostra le spese collegate', (
    tester,
  ) async {
    await monta(tester);
    expect(find.text('Aggiungi spesa collegata'), findsNothing);
  });
}
