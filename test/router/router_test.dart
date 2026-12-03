import 'package:casa/app.dart';
import 'package:casa/home/home.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/principale/schermata_casa.dart';
import 'package:casa/profile/profile.dart';
import 'package:casa/router/rotte.dart';
import 'package:casa/router/router.dart';
import 'package:casa/ui/formati.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  setUpAll(preparaFormati);

  group('redirectCasa', () {
    const home = '/home';

    test('durante la lettura dello stato si resta su /avvio', () {
      expect(redirectCasa(OnboardingStep.caricamento, home), Rotte.avvio);
      expect(redirectCasa(OnboardingStep.caricamento, Rotte.avvio), isNull);
    });

    test('ogni passo dell’onboarding porta a /onboarding', () {
      for (final passo in OnboardingStep.values.where(
        (p) =>
            p != OnboardingStep.caricamento && p != OnboardingStep.completato,
      )) {
        expect(redirectCasa(passo, home), Rotte.onboarding, reason: '$passo');
        expect(redirectCasa(passo, Rotte.onboarding), isNull, reason: '$passo');
      }
    });

    test('a onboarding completato si entra in Casa, dalla Home', () {
      for (final fuori in [
        '/',
        Rotte.avvio,
        Rotte.onboarding,
        '/sconosciuto',
      ]) {
        expect(redirectCasa(OnboardingStep.completato, fuori), home);
      }
      for (final destinazione in DestinazioneCasa.values) {
        expect(
          redirectCasa(OnboardingStep.completato, destinazione.percorso),
          isNull,
        );
      }
    });
  });

  group('indirizzi dell’app', () {
    late ProviderContainer contenitore;

    String indirizzo() => contenitore
        .read(routerProvider)
        .routerDelegate
        .currentConfiguration
        .uri
        .path;

    Future<void> mostra(WidgetTester tester) async {
      comeUnTelefono(tester);
      await tester.pumpWidget(
        conContenitore(contenitore, const CasaApp(supabaseConfigured: true)),
      );
      await tester.pumpAndSettle();
    }

    Finder vocePrincipale(String etichetta) => find.descendant(
      of: find.byKey(const Key('navigazione-personale')),
      matching: find.text(etichetta),
    );

    setUp(() async {
      contenitore = await casaCompletata(
        adesso: () => DateTime(2026, 11, 26, 10),
      );
    });

    testWidgets('Home, Wallet e Profilo hanno il loro indirizzo', (
      tester,
    ) async {
      await mostra(tester);
      expect(indirizzo(), '/home');
      final casa = tester.state(find.byType(SchermataCasa));

      await tester.ensureVisible(find.text('Wallet'));
      await tester.tap(find.text('Wallet'));
      await tester.pumpAndSettle();
      expect(indirizzo(), '/wallet');

      // Back torna alla Home, anche nell'indirizzo.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(indirizzo(), '/home');

      await tester.tap(vocePrincipale('Profilo'));
      await tester.pumpAndSettle();
      expect(indirizzo(), '/profilo');
      await tester.tap(vocePrincipale('Home'));
      await tester.pumpAndSettle();
      expect(indirizzo(), '/home');

      // Sempre la stessa pagina: niente stato perso tra le destinazioni.
      expect(tester.state(find.byType(SchermataCasa)), same(casa));
      expect(tester.takeException(), isNull);
    });

    testWidgets('andare a /wallet da fuori apre il Wallet e Back torna Home', (
      tester,
    ) async {
      await mostra(tester);
      contenitore.read(routerProvider).go('/wallet');
      await tester.pumpAndSettle();
      expect(find.text('Wallet').hitTestable(), findsOneWidget);
      expect(find.text('Danila 👋').hitTestable(), findsOneWidget);
      expect(
        Navigator.of(tester.element(find.byType(SchermataCasa))).canPop(),
        isTrue,
      );

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(indirizzo(), '/home');
      expect(find.text('Casa attiva:'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('dopo "Esci" si va a /onboarding, senza la Casa di prima', (
      tester,
    ) async {
      await mostra(tester);
      await contenitore.read(onboardingControllerProvider).esci();
      await tester.pumpAndSettle();
      expect(indirizzo(), Rotte.onboarding);
      expect(find.text('Benvenuto a Casa'), findsOneWidget);
      expect(find.byType(SchermataCasa), findsNothing);
    });

    testWidgets('un indirizzo sconosciuto porta alla Home', (tester) async {
      await mostra(tester);
      contenitore.read(routerProvider).go('/sconosciuto');
      await tester.pumpAndSettle();
      expect(indirizzo(), '/home');
    });
  });

  testWidgets('mentre si legge lo stato l’indirizzo è /avvio', (tester) async {
    final contenitore = contenitoreDiProva(
      auth: FakeAuthRepository(userId: 'u1'),
      profiles: FakeProfileRepository(
        profilo: const Profile(id: 'u1', nome: 'Danila'),
      ),
      homes: FakeHomeRepository(
        casa: const Home(id: 'h1', nome: 'Casa Rossi', codiceInvito: 'AB'),
      ),
    );
    await tester.pumpWidget(
      conContenitore(contenitore, const CasaApp(supabaseConfigured: true)),
    );
    await tester.pump();
    final router = contenitore.read(routerProvider);
    expect(router.routerDelegate.currentConfiguration.uri.path, Rotte.avvio);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await contenitore.read(onboardingControllerProvider).avvia();
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, '/home');
  });
}
