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
    String? utenteId,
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
                utenteId: utenteId,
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

  testWidgets('i menu mobili si aprono sotto il campo senza coprirlo', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await monta(tester, utenteId: 'u1', scala: 1.5);

    final assegnatario = find.byKey(const Key('attivita-assegnatario'));
    await tocca(tester, assegnatario);
    expect(
      tester.getTopLeft(find.text('Nessuno').hitTestable().last).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(assegnatario).dy),
    );
    await tocca(tester, find.text('Luca').last);

    final visibilita = find.byKey(const Key('attivita-visibilita'));
    await tocca(tester, visibilita);
    expect(
      tester.getTopLeft(find.text('Tutta la casa').hitTestable().last).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(visibilita).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('riservata a me e Luca: resta nella lista di chi la crea', (
    tester,
  ) async {
    repo
      ..utenteId = 'u1'
      ..membri = const {'u2': 'Luca'};
    await monta(tester, utenteId: 'u1');
    await tester.enterText(find.byKey(const Key('attivita-titolo')), 'Caldaia');
    await tocca(tester, find.byKey(const Key('attivita-assegnatario')));
    await tocca(tester, find.text('Luca').last);
    await tocca(tester, find.text('Tutta la casa'));
    await tocca(tester, find.text('Solo io e Luca').last);
    await tocca(tester, find.text('Alta'));
    await tocca(tester, find.bySemanticsLabel('Aggiungi allegato'));
    await tocca(tester, find.text('Scegli un PDF'));
    await tocca(tester, find.byKey(const Key('attivita-salva')));

    final salvata = repo.lista.single;
    expect(salvata.assegnataA, 'u2');
    expect(salvata.soloAssegnatario, isTrue);
    expect(salvata.creataDa, 'u1');
    expect(salvata.priorita, PrioritaAttivita.alta);
    // Chi l'ha creata continua a vederla: una sola chiamata, niente bozza.
    expect(controller.aperte.map((a) => a.id), [salvata.id]);
    expect(repo.salvaChiamate, 1);
    expect(allegati.chiamateCarica, 1);
    expect(find.text('Attività salvata'), findsOneWidget);
  });

  testWidgets('orari facoltativi: la fine deve essere dopo l’inizio', (
    tester,
  ) async {
    final attivita = attivitaDiProva(
      'a',
      'Caldaia',
      scadenza: DateTime(2026, 12, 1),
    );
    repo.lista.add(attivita);
    await monta(tester, attivita: attivita);
    await tocca(tester, find.text('Aggiungi orario'));

    Future<void> impostaOra(String etichetta, String ora) async {
      await tocca(tester, find.text(etichetta));
      final dialogo = find.byType(TimePickerDialog);
      final localizzazioni = MaterialLocalizations.of(tester.element(dialogo));
      await tocca(
        tester,
        find.byTooltip(localizzazioni.inputTimeModeButtonLabel),
      );
      final campi = find.descendant(
        of: dialogo,
        matching: find.byType(TextFormField),
      );
      await tester.enterText(campi.at(0), ora);
      await tester.enterText(campi.at(1), '00');
      await tocca(tester, find.text('OK'));
    }

    await impostaOra('Inizio', '11');
    await impostaOra('Fine', '09');
    final salva = find.byKey(const Key('attivita-salva'));
    await tocca(tester, salva);
    expect(find.text("La fine deve essere dopo l'inizio"), findsOneWidget);
    expect(repo.salvaChiamate, 0);

    await tocca(tester, find.byTooltip('Togli orario di inizio'));
    await tocca(tester, salva);
    expect(repo.lista.single.inizioMinuti, isNull);
    expect(repo.lista.single.fineMinuti, 540);
    expect(find.text('Attività salvata'), findsOneWidget);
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

  for (final luminosita in Brightness.values) {
    testWidgets('il cestino è visibile nel tema ${luminosita.name}', (
      tester,
    ) async {
      final a = attivitaDiProva('a', 'Rubinetto');
      repo.lista.add(a);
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
                  attivita: a,
                  nomiMembri: const {},
                  spese: spese,
                  apriSpesa: ({spesa, attivitaIniziale}) async {},
                ),
              ),
            ),
            child: const Text('apri'),
          ),
        ),
        luminosita: luminosita,
      );
      await tester.tap(find.text('apri'));
      await tester.pumpAndSettle();
      final icona = tester.widget<IconButton>(
        find.descendant(
          of: find.byKey(const Key('attivita-elimina')),
          matching: find.byType(IconButton),
        ),
      );
      final c = luminosita == Brightness.dark
          ? CasaColori.scuro
          : CasaColori.chiaro;
      // Lo stesso colore dei testi di errore: contrasto garantito dal tema.
      expect(icona.color, c.erroreTesto);
    });
  }

  testWidgets('assegnata a me: scelgo se la vedo solo io o tutta la casa', (
    tester,
  ) async {
    repo.utenteId = 'u1';
    await monta(tester, utenteId: 'u1');
    await tester.enterText(
      find.byKey(const Key('attivita-titolo')),
      'Dentista',
    );
    await tocca(tester, find.byKey(const Key('attivita-assegnatario')));
    await tocca(tester, find.text('Me').last);
    // Di base resta di tutta la casa.
    expect(find.text('Tutta la casa'), findsOneWidget);
    await tocca(tester, find.byKey(const Key('attivita-visibilita')));
    await tocca(tester, find.text('Solo io').last);
    await tocca(tester, find.byKey(const Key('attivita-salva')));

    final salvata = repo.lista.single;
    expect(salvata.assegnataA, 'u1');
    expect(salvata.soloAssegnatario, isTrue);
    expect(controller.aperte.single.id, salvata.id);
  });

  testWidgets('togliere l’assegnatario la rende di tutta la casa', (
    tester,
  ) async {
    repo.utenteId = 'u1';
    await monta(tester, utenteId: 'u1');
    await tocca(tester, find.byKey(const Key('attivita-assegnatario')));
    await tocca(tester, find.text('Luca').last);
    await tocca(tester, find.byKey(const Key('attivita-visibilita')));
    await tocca(tester, find.text('Solo io e Luca').last);
    await tocca(tester, find.byKey(const Key('attivita-assegnatario')));
    await tocca(tester, find.text('Nessuno').last);
    expect(find.byKey(const Key('attivita-visibilita')), findsNothing);
    expect(find.text('Visibile a tutta la casa'), findsOneWidget);
  });

  testWidgets('un terzo membro vede chi potrà ancora aprirla', (tester) async {
    repo.utenteId = 'u3';
    final a = Attivita(
      id: 'a',
      titolo: 'Caldaia',
      assegnataA: 'u2',
      creataDa: 'u1',
      creataIl: DateTime(2026, 11, 28),
    );
    repo.lista.add(a);
    repo.membri = const {'u1': 'Anna', 'u2': 'Luca'};
    await monta(tester, attivita: a, utenteId: 'u3');
    await tocca(tester, find.byKey(const Key('attivita-visibilita')));
    expect(find.text('Solo Anna e Luca').last, findsOneWidget);
  });

  testWidgets('il cestino chiede conferma ed elimina con gli allegati', (
    tester,
  ) async {
    final a = attivitaDiProva('a', 'Rubinetto');
    repo.lista.add(a);
    await monta(tester, attivita: a);
    await tocca(tester, find.byTooltip('Elimina attività'));
    expect(find.text("Eliminare l'attività?"), findsOneWidget);
    // Il dialogo mostra il cestino 3D.
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is ResizeImage &&
              ((w.image as ResizeImage).imageProvider as AssetImage)
                      .assetName ==
                  Immagini.cestino,
        ),
      ),
      findsOneWidget,
    );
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
