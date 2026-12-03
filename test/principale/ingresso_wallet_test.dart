import 'package:casa/principale/schermate/home_personale_page.dart';
import 'package:casa/principale/schermata_casa.dart';
import 'package:casa/router/rotte.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  Future<void> mostra(
    WidgetTester tester, {
    Brightness luminosita = Brightness.light,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    // Le rotte reali di Home, Wallet, Attività e Profilo, con moduli finti.
    final router = GoRouter(
      initialLocation: DestinazioneCasa.home.percorso,
      routes: rotteCasa(
        chiave: () => const ValueKey('casa'),
        costruisci: (context, destinazione, vai) => SchermataCasa(
          nome: 'Danila',
          destinazione: destinazione,
          onDestinazione: vai,
          walletBuilder: (onHome) => Scaffold(
            body: Column(
              children: [
                const Text('Dashboard Wallet'),
                const TextField(),
                TextButton(onPressed: onHome, child: const Text('Torna Home')),
              ],
            ),
          ),
          attivitaBuilder: (onHome, _) => Scaffold(
            body: Column(
              children: [
                const Text('Pagina Attività'),
                TextButton(onPressed: onHome, child: const Text('Torna Home')),
              ],
            ),
          ),
          profiloBuilder: () => const Text('Profilo'),
        ),
      ),
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: luminosita == Brightness.dark ? temaScuro : temaChiaro,
        routerConfig: router,
      ),
    );

    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Wallet'));
    await tester.pumpAndSettle();
  }

  Future<void> apri(WidgetTester tester) async {
    await tester.tap(find.text('Wallet'));
    await tester.pump();
  }

  Finder getIcona() => find.byKey(const Key('icona-ingresso-modulo'));

  Finder modulo(String titolo) => find.byKey(Key('modulo-$titolo'));

  Finder scalaDi(String titolo) =>
      find.ancestor(of: modulo(titolo), matching: find.byType(AnimatedScale));

  testWidgets(
    'solo Wallet e Attività reagiscono al tocco e aprono senza attendere',
    (tester) async {
      await mostra(tester);
      final wallet = modulo('Wallet');
      final scala = scalaDi('Wallet');
      expect(scalaDi('Attività'), findsOneWidget);
      expect(scala, findsOneWidget);
      final gesto = await tester.startGesture(tester.getCenter(wallet));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));
      final trasformazione = find.descendant(
        of: scala,
        matching: find.byType(ScaleTransition),
      );
      expect(
        tester.widget<ScaleTransition>(trasformazione).scale.value,
        lessThan(1),
      );
      await gesto.up();
      await tester.pump();
      expect(Navigator.of(tester.element(wallet)).canPop(), isTrue);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Torna Home'));
      await tester.pumpAndSettle();
      for (final titolo in ['Archivio', 'Persone', 'Impostazioni']) {
        expect(modulo(titolo), findsOneWidget);
        expect(scalaDi(titolo), findsNothing);
      }
    },
  );

  testWidgets('Attività apre la sua pagina con l’icona del calendario', (
    tester,
  ) async {
    await mostra(tester);
    await tester.tap(find.text('Attività'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 140));
    expect(getIcona(), findsOneWidget);
    final immagine = tester.widget<ImmagineIcona>(
      find.descendant(of: getIcona(), matching: find.byType(ImmagineIcona)),
    );
    expect(immagine.percorso, Immagini.calendario);
    await tester.pumpAndSettle();
    expect(find.text('Pagina Attività').hitTestable(), findsOneWidget);
    expect(find.text('Dashboard Wallet').hitTestable(), findsNothing);
    await tester.tap(find.text('Torna Home').hitTestable());
    await tester.pumpAndSettle();
    expect(find.text('Pagina Attività').hitTestable(), findsNothing);

    // Il Wallet torna a usare la sua icona.
    await apri(tester);
    await tester.pump(const Duration(milliseconds: 140));
    expect(
      tester
          .widget<ImmagineIcona>(
            find.descendant(
              of: getIcona(),
              matching: find.byType(ImmagineIcona),
            ),
          )
          .percorso,
      Immagini.portafoglio,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  for (final luminosita in Brightness.values) {
    testWidgets('ingresso fluido e ritorno breve in tema ${luminosita.name}', (
      tester,
    ) async {
      await mostra(tester, luminosita: luminosita);
      final home = tester.element(find.byType(HomePersonalePage));
      final navigator = Navigator.of(home);
      await apri(tester);
      expect(navigator.canPop(), isTrue, reason: 'La navigazione è immediata');
      expect(find.text('Dashboard Wallet'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 140));
      expect(getIcona(), findsOneWidget);
      expect(tester.getCenter(getIcona()), const Offset(195, 422));
      final immagine = tester.widget<ImmagineIcona>(
        find.descendant(of: getIcona(), matching: find.byType(ImmagineIcona)),
      );
      expect(immagine.percorso, Immagini.portafoglio);
      for (final key in ['modulo-origine', 'modulo-destinazione']) {
        final fade = tester.widget<FadeTransition>(find.byKey(Key(key)));
        expect(fade.opacity.value, inExclusiveRange(0, 1));
      }
      expect(find.text('Dashboard Wallet').hitTestable(), findsNothing);
      await tester.pump(const Duration(milliseconds: 270));
      expect(getIcona(), findsNothing);
      expect(find.byType(HomePersonalePage), findsNothing);
      expect(find.text('Dashboard Wallet').hitTestable(), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Stato conservato');
      await tester.tap(find.text('Torna Home'));
      await tester.pump();
      expect(getIcona(), findsNothing);
      await tester.pump(const Duration(milliseconds: 170));
      expect(tester.element(find.byType(HomePersonalePage)), same(home));
      expect(navigator.canPop(), isFalse);
      await apri(tester);
      await tester.pumpAndSettle();
      expect(find.text('Stato conservato'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'tap ripetuti creano un solo ingresso e Back interrompe apertura',
    (tester) async {
      await mostra(tester);
      final onWallet = tester
          .widget<HomePersonalePage>(find.byType(HomePersonalePage))
          .onWallet;
      onWallet();
      onWallet();
      onWallet();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(getIcona(), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(getIcona(), findsNothing);
      await tester.pump(const Duration(milliseconds: 170));
      expect(find.text('Wallet'), findsOneWidget);
      expect(
        Navigator.of(tester.element(find.text('Wallet'))).canPop(),
        isFalse,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('movimento ridotto salta icona e compressione', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await mostra(tester);
    final wallet = modulo('Wallet');
    final gesto = await tester.startGesture(tester.getCenter(wallet));
    await tester.pump(const Duration(milliseconds: 100));
    expect(tester.widget<AnimatedScale>(scalaDi('Wallet')).scale, 1);
    await gesto.up();
    await tester.pump();
    expect(getIcona(), findsNothing);
    expect(find.text('Dashboard Wallet').hitTestable(), findsOneWidget);
    expect(find.byType(HomePersonalePage), findsNothing);
    await tester.tap(find.text('Torna Home'));
    await tester.pump();
    expect(find.text('Wallet').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'riduzione movimento durante ingresso termina subito transizione',
    (tester) async {
      await mostra(tester);
      await apri(tester);
      await tester.pump(const Duration(milliseconds: 100));
      expect(getIcona(), findsOneWidget);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pump();
      expect(getIcona(), findsNothing);
      expect(find.text('Dashboard Wallet').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('moduli futuri e Profilo non avviano ingresso', (tester) async {
    await mostra(tester);
    for (final titolo in [
      'Archivio',
      'Persone',
      'Impostazioni',
      'Il mio diario',
    ]) {
      await tester.ensureVisible(find.text(titolo));
      await tester.tap(find.text(titolo));
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Funzionalità in arrivo'), findsOneWidget);
      expect(getIcona(), findsNothing);
      await tester.pumpAndSettle();
    }
    await tester.tap(
      find.descendant(
        of: find.byType(BarraPersonale),
        matching: find.text('Profilo'),
      ),
    );
    await tester.pumpAndSettle();
    expect(getIcona(), findsNothing);
    expect(find.text('Profilo'), findsWidgets);
  });

  testWidgets(
    'dispose durante ingresso non lascia ticker o callback pendenti',
    (tester) async {
      await mostra(tester);
      await apri(tester);
      await tester.pump(const Duration(milliseconds: 100));
      expect(getIcona(), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
