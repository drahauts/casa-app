import 'dart:ui' show Tristate;

import 'package:casa/app.dart';
import 'package:casa/attivita/schermate/modulo_attivita_page.dart';
import 'package:casa/dashboard/dashboard_page.dart';
import 'package:casa/impostazioni/impostazioni_page.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/principale/schermate/home_personale_page.dart';
import 'package:casa/router/router.dart';
import 'package:casa/sessione/sessione.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/spese/spese_page.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../ui/aiuto.dart';

void main() {
  setUpAll(preparaFormati);

  late ProviderContainer contenitore;
  late OnboardingController onboarding;
  late FakeSpeseRepository spese;
  late FakeAttivitaRepository attivita;

  setUp(() async {
    spese = FakeSpeseRepository();
    attivita = FakeAttivitaRepository([
      attivitaDiProva('a1', 'Riparare il rubinetto'),
    ]);
    contenitore = await casaCompletata(
      spese: spese,
      attivita: attivita,
      adesso: () => DateTime(2026, 11, 26, 10),
    );
    onboarding = contenitore.read(onboardingControllerProvider);
  });

  Future<void> mostra(WidgetTester tester) async {
    await tester.pumpWidget(
      conContenitore(contenitore, const CasaApp(supabaseConfigured: true)),
    );
    await tester.pumpAndSettle();
  }

  Future<void> apriWallet(WidgetTester tester) async {
    await tester.ensureVisible(find.text('Wallet'));
    await tester.tap(find.text('Wallet'));
    await tester.pumpAndSettle();
  }

  Finder vocePrincipale(String etichetta) => find.descendant(
    of: find.byKey(const Key('navigazione-personale')),
    matching: find.text(etichetta),
  );

  testWidgets(
    'Home e Profilo condividono Scaffold, sfondo e istanza della barra',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 34);
      addTearDown(tester.view.reset);
      await mostra(tester);
      final scaffold = tester.element(find.byType(Scaffold));
      final barra = tester.element(find.byType(BarraPersonale));
      final rettangoloBarra = tester.getRect(find.byType(BarraPersonale));
      final aree = <String, Rect>{
        for (final nome in ['Case', 'Esplora', 'Home', 'Avvisi', 'Profilo'])
          nome: tester.getRect(
            find
                .ancestor(
                  of: vocePrincipale(nome),
                  matching: find.byType(InkWell),
                )
                .first,
          ),
      };
      await tester.tap(vocePrincipale('Profilo'));
      await tester.pumpAndSettle();
      expect(tester.element(find.byType(Scaffold)), same(scaffold));
      expect(tester.element(find.byType(BarraPersonale)), same(barra));
      expect(tester.getRect(find.byType(BarraPersonale)), rettangoloBarra);
      final listaProfilo = find.descendant(
        of: find.byType(ImpostazioniPage),
        matching: find.byType(ListView),
      );
      expect(
        tester.getRect(listaProfilo).bottom,
        lessThanOrEqualTo(rettangoloBarra.top),
        reason: 'Il contenuto del Profilo non deve scorrere sotto la barra',
      );
      expect(
        tester.getRect(find.byType(SfondoCasa)),
        const Rect.fromLTWH(0, 0, 390, 844),
      );
      expect(find.byType(Scaffold), findsOneWidget);
      expect(find.byType(BarraPersonale), findsOneWidget);
      // Anche titolo e componenti restano quelli della pagina originale del Wallet.
      expect(find.text('Impostazioni'), findsOneWidget);
      expect(find.byType(AvatarCasa), findsOneWidget);
      expect(find.byType(CardCodiceInvito), findsOneWidget);
      for (final nome in aree.keys) {
        expect(
          tester.getRect(
            find
                .ancestor(
                  of: vocePrincipale(nome),
                  matching: find.byType(InkWell),
                )
                .first,
          ),
          aree[nome],
        );
      }
    },
  );

  testWidgets(
    'Esci appartiene alla lista del Profilo e scorre sopra la barra',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 34);
      addTearDown(tester.view.reset);
      await mostra(tester);
      await tester.tap(vocePrincipale('Profilo'));
      await tester.pumpAndSettle();
      final lista = find.descendant(
        of: find.byType(ImpostazioniPage),
        matching: find.byType(ListView),
      );
      final uscita = find.widgetWithText(OutlinedButton, 'Esci');
      await tester.scrollUntilVisible(
        uscita,
        150,
        scrollable: find.descendant(
          of: lista,
          matching: find.byType(Scrollable),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.ancestor(of: uscita, matching: lista), findsOneWidget);
      expect(
        tester.getRect(uscita).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(BarraPersonale)).top),
      );
      expect(uscita.hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Profilo riusa dati e controller, seleziona la barra e torna Home',
    (tester) async {
      final semantica = tester.ensureSemantics();
      await mostra(tester);
      await tester.tap(vocePrincipale('Profilo'));
      await tester.pumpAndSettle();
      expect(find.byType(ImpostazioniPage), findsOneWidget);
      expect(
        ProviderScope.containerOf(tester.element(find.byType(ImpostazioniPage)))
            .read(onboardingControllerProvider),
        same(onboarding),
      );
      expect(find.text('Danila'), findsOneWidget);
      expect(find.text('Codice invito: ABCD2345'), findsOneWidget);
      expect(find.text('Esci'), findsOneWidget);
      expect(find.text('Funzionalità in arrivo'), findsNothing);
      expect(find.byType(BarraPersonale), findsOneWidget);
      expect(find.byType(BarraCasa), findsNothing);
      for (final (nome, selezionata) in [('Home', false), ('Profilo', true)]) {
        final voce = find.descendant(
          of: find.byKey(const Key('navigazione-personale')),
          matching: find.bySemanticsLabel(nome),
        );
        expect(
          tester.getSemantics(voce).flagsCollection.isSelected,
          selezionata ? Tristate.isTrue : Tristate.isFalse,
        );
      }
      await tester.tap(vocePrincipale('Profilo'));
      await tester.pumpAndSettle();
      await tester.tap(vocePrincipale('Avvisi'));
      await tester.pumpAndSettle();
      expect(find.text('Funzionalità in arrivo'), findsOneWidget);
      expect(find.byType(ImpostazioniPage), findsOneWidget);
      await tester.tap(vocePrincipale('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Wallet'), findsOneWidget);
      expect(find.byType(ImpostazioniPage), findsNothing);
      expect(find.text('Funzionalità in arrivo'), findsNothing);
      expect(
        Navigator.of(tester.element(find.text('Wallet'))).canPop(),
        isFalse,
      );
      await tester.tap(vocePrincipale('Profilo'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Wallet'), findsOneWidget);
      semantica.dispose();
    },
  );

  testWidgets('Profilo copia il codice e conserva lo stato Wallet al ritorno', (
    tester,
  ) async {
    String? copiato;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copiato = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await mostra(tester);
    await apriWallet(tester);
    expect(find.byTooltip('Impostazioni'), findsNothing);
    await tester.tap(find.byKey(const ValueKey(SchedaCasa.storico)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Torna alla Home personale'));
    await tester.pumpAndSettle();
    await tester.tap(vocePrincipale('Profilo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Codice invito: ABCD2345'));
    await tester.pumpAndSettle();
    expect(copiato, 'ABCD2345');
    expect(find.text('Codice copiato'), findsOneWidget);
    await tester.tap(find.byTooltip('Indietro'));
    await tester.pumpAndSettle();
    await apriWallet(tester);
    expect(find.text('Cerca nello storico'), findsOneWidget);
    expect(spese.daPagareChiamate, 1);
    expect(find.byType(BarraPersonale), findsNothing);
  });

  testWidgets('logout dal Profilo e nuovo accesso azzerano la cronologia', (
    tester,
  ) async {
    await mostra(tester);
    await tester.tap(vocePrincipale('Profilo'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Esci'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Esci'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Esci'));
    await tester.pumpAndSettle();
    expect(find.text('Benvenuto a Casa'), findsOneWidget);
    await onboarding.accedi('danila@example.com', 'password');
    await tester.pumpAndSettle();
    expect(find.text('Wallet'), findsOneWidget);
    expect(find.byType(ImpostazioniPage), findsNothing);
    expect(Navigator.of(tester.element(find.text('Wallet'))).canPop(), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('l’ingresso autenticato è la Home personale con la casa reale', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await mostra(tester);
    expect(find.text('Danila 👋'), findsOneWidget);
    expect(find.text('Casa attiva:'), findsOneWidget);
    // Il nome della casa sta nel selettore e sotto la Casa al centro.
    final casa = contenitore.read(sessioneCorrenteProvider).casaAttiva!;
    expect(find.text(casa.nome), findsNWidgets(2));
    expect(
      find.descendant(
        of: find.byKey(const Key('casa-centrale')),
        matching: find.text(casa.nome),
      ),

      findsOneWidget,
    );
    for (final modulo in [
      'Wallet',
      'Attività',
      'Persone',
      'Impostazioni',
      'Archivio',
    ]) {
      expect(
        find.descendant(
          of: find.byKey(const Key('orbita-moduli')),
          matching: find.text(modulo),
        ),
        findsOneWidget,
      );
    }
    expect(find.text('Wallet'), findsOneWidget);
    expect(find.byType(DashboardPage), findsNothing);
    expect(find.byType(BarraCasa), findsNothing);
    expect(find.byTooltip('Aggiungi'), findsNothing);
    final barra = find.byKey(const Key('navigazione-personale'));
    final etichette = tester
        .widgetList<Text>(
          find.descendant(of: barra, matching: find.byType(Text)),
        )
        .map((testo) => testo.data)
        .toList();
    expect(etichette, ['Case', 'Esplora', 'Home', 'Avvisi', 'Profilo']);
    final home = find.descendant(
      of: barra,
      matching: find.bySemanticsLabel('Home'),
    );
    expect(
      tester.getSemantics(home).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    semantica.dispose();
  });

  testWidgets(
    'le funzioni future mostrano il messaggio senza cambiare schermata',
    (tester) async {
      await mostra(tester);
      for (final etichetta in ['Case', 'Esplora', 'Home', 'Avvisi']) {
        final voce = find.descendant(
          of: find.byKey(const Key('navigazione-personale')),
          matching: find.text(etichetta),
        );
        await tester.tap(voce);
        await tester.pumpAndSettle();
        if (etichetta != 'Home') {
          expect(find.text('Funzionalità in arrivo'), findsOneWidget);
        }
        expect(find.text('Wallet'), findsOneWidget);
        expect(find.byType(DashboardPage), findsNothing);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(find.text('Funzionalità in arrivo'), findsNothing);
      }
      for (final voce in [
        find.byTooltip('Notifiche'),
        find.text('Archivio'),
        find.text('Persone'),
        find.text('Impostazioni'),
        find.text('Il mio diario'),
      ]) {
        await tester.ensureVisible(voce);
        await tester.tap(voce);
        await tester.pumpAndSettle();
        expect(find.text('Funzionalità in arrivo'), findsOneWidget);
        expect(find.byType(DashboardPage), findsNothing);
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(find.text('Funzionalità in arrivo'), findsNothing);
      }
    },
  );

  testWidgets('la Casa al centro e il selettore non fanno niente al tocco', (
    tester,
  ) async {
    await mostra(tester);
    for (final voce in [
      find.byKey(const Key('casa-attiva')),
      find.byKey(const Key('casa-centrale')),
    ]) {
      await tester.ensureVisible(voce);
      await tester.tap(voce, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.text('Funzionalità in arrivo'), findsNothing);
      expect(find.byType(DashboardPage), findsNothing);
      expect(find.byType(HomePersonalePage), findsOneWidget);
    }
    // Nel selettore non c'è più la freccia di un menu.
    expect(
      find.descendant(
        of: find.byKey(const Key('casa-attiva')),
        matching: find.byIcon(Icons.keyboard_arrow_down_rounded),
      ),
      findsNothing,
    );
  });

  group('modulo Attività', () {
    String indirizzo() => contenitore
        .read(routerProvider)
        .routerDelegate
        .currentConfiguration
        .uri
        .path;

    Future<void> home(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Torna alla Home personale'));
      await tester.pumpAndSettle();
    }

    Future<void> apriAttivita(WidgetTester tester) async {
      await tester.ensureVisible(find.text('Attività'));
      await tester.tap(find.text('Attività'));
      await tester.pumpAndSettle();
    }

    testWidgets('Attività apre la sua pagina, senza la barra del Wallet', (
      tester,
    ) async {
      await mostra(tester);
      await apriAttivita(tester);
      expect(indirizzo(), '/attivita');
      expect(find.byType(ModuloAttivitaPage), findsOneWidget);
      expect(find.text('Riparare il rubinetto'), findsWidgets);
      expect(find.byType(BarraCasa), findsNothing);
      expect(find.byType(DashboardPage), findsNothing);
      expect(find.byType(BarraPersonale), findsNothing);

      await home(tester);
      expect(indirizzo(), '/home');
      expect(find.byType(ModuloAttivitaPage), findsNothing);
      expect(find.text('Casa attiva:'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Back da Attività torna alla Home', (tester) async {
      await mostra(tester);
      await apriAttivita(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(indirizzo(), '/home');
      expect(find.byType(ModuloAttivitaPage), findsNothing);
      expect(
        Navigator.of(tester.element(find.text('Wallet'))).canPop(),
        isFalse,
      );
    });

    testWidgets('il + di Attività apre il modulo di una nuova attività', (
      tester,
    ) async {
      await mostra(tester);
      await apriAttivita(tester);
      await tester.tap(find.byTooltip('Aggiungi'));
      await tester.pumpAndSettle();
      expect(find.text('Nuova attività'), findsOneWidget);
      expect(find.text('Nuova spesa'), findsNothing);
    });

    testWidgets('Wallet riapre l’ultima scheda visitata, anche dopo Attività', (
      tester,
    ) async {
      await mostra(tester);
      await apriWallet(tester);
      expect(find.byType(DashboardPage), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey(SchedaCasa.spese)));
      await tester.pumpAndSettle();
      expect(find.byType(SpesePage), findsOneWidget);
      await home(tester);

      await apriAttivita(tester);
      expect(find.byType(ModuloAttivitaPage), findsOneWidget);
      expect(find.byType(SpesePage), findsNothing);
      await home(tester);

      await apriWallet(tester);
      expect(indirizzo(), '/wallet');
      expect(find.byType(SpesePage), findsOneWidget);
      expect(find.byType(ModuloAttivitaPage), findsNothing);
      expect(spese.daPagareChiamate, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Wallet e Attività condividono le stesse attività', (
      tester,
    ) async {
      await mostra(tester);
      await apriAttivita(tester);
      expect(attivita.aperteChiamate, 1);
      await home(tester);
      await apriWallet(tester);
      // La Dashboard del Wallet mostra la stessa lista, senza rileggerla.
      await tester.scrollUntilVisible(
        find.text('Riparare il rubinetto'),
        200,
        scrollable: find
            .descendant(
              of: find.byType(DashboardPage),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Riparare il rubinetto'), findsOneWidget);
      expect(attivita.aperteChiamate, 1);
    });

    testWidgets('"Vedi tutte" nel Wallet porta ad Attività tramite il router', (
      tester,
    ) async {
      comeUnTelefono(tester);
      await mostra(tester);
      await apriWallet(tester);
      final vediTutte = find.widgetWithText(TextButton, 'Vedi tutte');
      await tester.scrollUntilVisible(
        vediTutte,
        200,
        scrollable: find
            .descendant(
              of: find.byType(DashboardPage),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.tap(vediTutte);
      await tester.pumpAndSettle();
      expect(indirizzo(), '/attivita');
      expect(find.byType(ModuloAttivitaPage), findsOneWidget);
      expect(find.byType(DashboardPage), findsNothing);

      // Una sola voce di cronologia: Back torna alla Home.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(indirizzo(), '/home');
      expect(find.text('Casa attiva:'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('Wallet conserva spese, attività, storico e scheda al ritorno', (
    tester,
  ) async {
    spese.spese.add(
      Spesa(
        id: 's1',
        titolo: 'Bolletta luce',
        importo: 84,
        categoria: CategoriaSpesa.luce,
        scadenza: DateTime(2026, 11, 28),
      ),
    );
    await mostra(tester);
    await apriWallet(tester);
    expect(find.byType(DashboardPage), findsOneWidget);
    expect(find.byType(BarraCasa), findsOneWidget);
    expect(find.byKey(const Key('navigazione-personale')), findsNothing);
    await tester.tap(find.byKey(const ValueKey(SchedaCasa.spese)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bolletta luce'));
    await tester.pumpAndSettle();
    expect(find.text('Modifica spesa'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(BarraCasa), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey(SchedaCasa.storico)));

    await tester.pumpAndSettle();
    expect(find.text('Cerca nello storico'), findsOneWidget);
    await tester.tap(find.byTooltip('Torna alla Home personale'));
    await tester.pumpAndSettle();
    expect(find.text('Wallet'), findsOneWidget);
    await apriWallet(tester);
    expect(find.text('Cerca nello storico'), findsOneWidget);
    expect(spese.daPagareChiamate, 1);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Wallet'), findsOneWidget);
    expect(find.byType(BarraCasa), findsNothing);
  });

  testWidgets(
    'filtri, ricerca e scroll del Wallet sopravvivono a Home e cambio tema',
    (tester) async {
      comeUnTelefono(tester);
      spese.spese.addAll([
        for (var i = 0; i < 20; i++)
          Spesa(
            id: 's$i',
            titolo: 'Bolletta $i',
            importo: 10,
            categoria: CategoriaSpesa.luce,
            scadenza: DateTime(2026, 11, 28),
          ),
        Spesa(
          id: 'affitto',
          titolo: 'Affitto',
          importo: 500,
          categoria: CategoriaSpesa.affitto,
          scadenza: DateTime(2026, 11, 28),
        ),
      ]);
      await mostra(tester);
      await apriWallet(tester);
      final luce = find.byWidgetPredicate(
        (w) => w is RiquadroCategoria && w.categoria == CategoriaSpesa.luce,
      );
      await tester.ensureVisible(luce);
      await tester.tap(luce);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.descendant(
          of: find.byType(SearchBar),
          matching: find.byType(TextField),
        ),
        'Bolletta',
      );
      await tester.pumpAndSettle();
      final scroll = find
          .descendant(
            of: find.byType(SpesePage),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.drag(scroll, const Offset(0, -350));
      await tester.pumpAndSettle();
      final posizione = tester.state<ScrollableState>(scroll).position.pixels;
      expect(posizione, greaterThan(0));
      await tester.tap(find.byTooltip('Torna alla Home personale'));
      await tester.pumpAndSettle();
      await apriWallet(tester);
      expect(tester.state<ScrollableState>(scroll).position.pixels, posizione);
      tester.view.physicalSize = const Size(320, 700);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpAndSettle();
      await tester.drag(scroll, const Offset(0, 700));
      await tester.pumpAndSettle();
      expect(
        tester.widget<SearchBar>(find.byType(SearchBar)).controller!.text,
        'Bolletta',
      );
      expect(find.widgetWithText(InputChip, 'Luce'), findsOneWidget);
      expect(find.text('Affitto'), findsNothing);
      expect(spese.daPagareChiamate, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'un nuovo accesso alla stessa casa riparte dalla Home senza vecchia cronologia',
    (tester) async {
      await mostra(tester);
      await apriWallet(tester);
      await onboarding.esci();
      await tester.pumpAndSettle();
      expect(find.text('Benvenuto a Casa'), findsOneWidget);
      await onboarding.accedi('danila@example.com', 'password');
      await tester.pumpAndSettle();
      expect(find.text('Wallet'), findsOneWidget);
      expect(
        Navigator.of(tester.element(find.text('Wallet'))).canPop(),
        isFalse,
      );
      await apriWallet(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        Navigator.of(tester.element(find.text('Wallet'))).canPop(),
        isFalse,
      );
      expect(spese.daPagareChiamate, 2);
    },
  );

  testWidgets('senza contesto Casa la Home mostra uno stato neutro', (
    tester,
  ) async {
    await mostraNelKit(
      tester,
      HomePersonalePage(onWallet: () {}, onAttivita: () {}),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nessuna casa selezionata'), findsNWidgets(2));
    expect(find.text('Ciao 👋'), findsOneWidget);
    expect(find.text('Casa Rossi'), findsNothing);
  });

  for (final luminosita in Brightness.values) {
    for (final larghezza in [320.0, 390.0, 480.0]) {
      testWidgets(
        'Home $luminosita a $larghezza px con testo 1,5× e safe area',
        (tester) async {
          tester.view.physicalSize = Size(larghezza, 700);
          tester.view.devicePixelRatio = 1;
          tester.view.padding = const FakeViewPadding(top: 24, bottom: 34);
          tester.platformDispatcher.platformBrightnessTestValue = luminosita;
          tester.platformDispatcher.textScaleFactorTestValue = 1.5;
          addTearDown(tester.view.reset);
          addTearDown(
            tester.platformDispatcher.clearPlatformBrightnessTestValue,
          );
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await mostra(tester);
          final immagini = <String>{};
          for (final titolo in [
            'Wallet',
            'Attività',
            'Archivio',
            'Persone',
            'Impostazioni',
            'Il mio diario',
          ]) {
            await tester.ensureVisible(find.text(titolo));
            await tester.pumpAndSettle();
            immagini.addAll(
              tester
                  .widgetList<Image>(find.byType(Image))
                  .map(
                    (immagine) => switch (immagine.image) {
                      ResizeImage(:final imageProvider) =>
                        (imageProvider as AssetImage).assetName,
                      AssetImage(:final assetName) => assetName,
                      _ => '',
                    },
                  ),
            );
            expect(tester.takeException(), isNull);
          }
          expect(
            immagini,
            containsAll([
              Immagini.casa,
              Immagini.portafoglio,
              'assets/icon/calenar.png',
              'assets/icon/archive.png',
              'assets/icon/person.png',
              'assets/icon/settings.png',
              'assets/icon/diary.png',
            ]),
          );
          final barra = tester.getRect(
            find.byKey(const Key('navigazione-personale')),
          );
          expect(barra.bottom, lessThanOrEqualTo(700 - 34));
          for (final etichetta in [
            'Case',
            'Esplora',
            'Home',
            'Avvisi',
            'Profilo',
          ]) {
            final testo = find.descendant(
              of: find.byKey(const Key('navigazione-personale')),
              matching: find.text(etichetta),
            );
            final area = tester.getSize(
              find.ancestor(of: testo, matching: find.byType(InkWell)).first,
            );
            expect(area.width, greaterThanOrEqualTo(Misure.areaMinima));
            expect(area.height, greaterThanOrEqualTo(Misure.areaMinima));
          }
        },
      );
    }
  }

  for (final luminosita in Brightness.values) {
    for (final (dimensioni, scala) in [
      (const Size(320, 568), 1.5),
      (const Size(390, 844), 1.0),
      (const Size(700, 320), 1.5),
    ]) {
      testWidgets(
        'Profilo $dimensioni, testo $scala× e safe area ($luminosita)',
        (tester) async {
          tester.view.physicalSize = dimensioni;
          tester.view.devicePixelRatio = 1;
          tester.view.padding = const FakeViewPadding(top: 24, bottom: 34);
          tester.platformDispatcher.platformBrightnessTestValue = luminosita;
          tester.platformDispatcher.textScaleFactorTestValue = scala;
          addTearDown(tester.view.reset);
          addTearDown(
            tester.platformDispatcher.clearPlatformBrightnessTestValue,
          );
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await mostra(tester);
          final barraHome = tester.getRect(find.byType(BarraPersonale));
          await tester.tap(vocePrincipale('Profilo'));
          await tester.pumpAndSettle();
          expect(tester.getRect(find.byType(BarraPersonale)), barraHome);
          final scorrimento = find.descendant(
            of: find.byType(ImpostazioniPage),
            matching: find.byType(Scrollable),
          );
          for (final testo in [
            'Casa Rossi',
            'Codice invito: ABCD2345',
            'Dai questo codice a chi vuole entrare nella casa.',
          ]) {
            await tester.scrollUntilVisible(
              find.text(testo),
              120,
              scrollable: scorrimento,
            );
            await tester.pumpAndSettle();
            final contenuto = tester.getRect(find.text(testo));
            expect(contenuto.top, greaterThanOrEqualTo(24));
            expect(contenuto.bottom, lessThanOrEqualTo(barraHome.top));
            expect(find.text(testo).hitTestable(), findsOneWidget);
          }
          await tester.scrollUntilVisible(
            find.widgetWithText(OutlinedButton, 'Esci'),
            150,
            scrollable: find.descendant(
              of: find.byType(ImpostazioniPage),
              matching: find.byType(Scrollable),
            ),
          );
          await tester.pumpAndSettle();
          final uscita = tester.getRect(
            find.widgetWithText(OutlinedButton, 'Esci'),
          );
          final barra = tester.getRect(
            find.byKey(const Key('navigazione-personale')),
          );
          expect(uscita.bottom, lessThanOrEqualTo(barra.top));
          expect(barra.bottom, lessThanOrEqualTo(dimensioni.height - 34));
          expect(tester.takeException(), isNull);
          await tester.tap(vocePrincipale('Home'));
          await tester.pumpAndSettle();
          expect(find.text('Wallet'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}
