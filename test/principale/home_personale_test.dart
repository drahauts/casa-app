import 'dart:ui' show Tristate;

import 'package:casa/app.dart';
import 'package:casa/dashboard/dashboard_page.dart';
import 'package:casa/impostazioni/impostazioni_page.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/principale/home_personale_page.dart';
import 'package:casa/spese/spesa.dart';
import 'package:casa/spese/spese_page.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../ui/aiuto.dart';

void main() {
  setUpAll(preparaFormati);

  late OnboardingController onboarding;
  late FakeSpeseRepository spese;
  late FakeAttivitaRepository attivita;

  setUp(() async {
    onboarding = await onboardingCompletato();
    spese = FakeSpeseRepository();
    attivita = FakeAttivitaRepository([
      attivitaDiProva('a1', 'Riparare il rubinetto'),
    ]);
  });

  Future<void> mostra(WidgetTester tester) async {
    await tester.pumpWidget(
      CasaApp(
        supabaseConfigured: true,
        controller: onboarding,
        spese: spese,
        attivita: attivita,
        allegati: (_) => FakeAllegatiRepository(),
        adesso: () => DateTime(2026, 11, 26, 10),
      ),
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
    'Profilo riusa dati e controller, seleziona la barra e torna Home',
    (tester) async {
      final semantica = tester.ensureSemantics();
      await mostra(tester);
      await tester.tap(vocePrincipale('Profilo'));
      await tester.pumpAndSettle();
      expect(find.byType(ImpostazioniPage), findsOneWidget);
      expect(
        tester
            .widget<ImpostazioniPage>(find.byType(ImpostazioniPage))
            .controller,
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
    await tester.tap(find.byKey(const ValueKey(SchedaCasa.attivita)));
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
    expect(find.text('Riparare il rubinetto'), findsWidgets);
    expect(spese.daPagareChiamate, 1);
    expect(find.byType(BarraPersonale), findsNothing);
  });

  testWidgets('logout dal Profilo e nuovo accesso azzerano la cronologia', (
    tester,
  ) async {
    await mostra(tester);
    await tester.tap(vocePrincipale('Profilo'));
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
    expect(find.text(onboarding.casa!.nome), findsOneWidget);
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
        find.byKey(const Key('casa-attiva')),
        find.byKey(const Key('sezione-case')),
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
    await tester.tap(find.byKey(const ValueKey(SchedaCasa.attivita)));
    await tester.pumpAndSettle();
    expect(find.text('Riparare il rubinetto'), findsWidgets);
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
      HomePersonalePage(onWallet: () {}, onHome: () {}, onProfilo: () {}),
    );
    await tester.pumpAndSettle();
    expect(find.text('Nessuna casa selezionata'), findsOneWidget);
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
    testWidgets('Profilo a 320 px con testo 1,5× e safe area ($luminosita)', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 34);
      tester.platformDispatcher.platformBrightnessTestValue = luminosita;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await mostra(tester);
      await tester.tap(vocePrincipale('Profilo'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Codice invito: ABCD2345'),
        120,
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
      expect(barra.bottom, lessThanOrEqualTo(568 - 34));
      expect(tester.takeException(), isNull);
      await tester.tap(vocePrincipale('Home'));
      await tester.pumpAndSettle();
      expect(find.text('Wallet'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
