import 'dart:async';

import 'package:casa/app.dart';
import 'package:casa/avvio/precaricamento_casa.dart';
import 'package:casa/core/app_exception.dart';
import 'package:casa/home/home.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/sessione/sessione.dart';
import 'package:casa/profile/profile.dart';
import 'package:casa/attivita/attivita_controller.dart';
import 'package:casa/attivita/schermate/modulo_attivita_page.dart';

import 'package:casa/spese/spese_controller.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  test(
    'carica insieme le spese e le attività della casa già riconosciuta',
    () async {
      final auth = FakeAuthRepository(userId: 'u1');
      final profiles = FakeProfileRepository(
        profilo: const Profile(id: 'u1', nome: 'Ada'),
      );
      final homes = FakeHomeRepository(
        casa: const Home(id: 'h1', nome: 'Casa', codiceInvito: 'ABCD2345'),
      );
      final speseRepository = FakeSpeseRepository();
      final attivitaRepository = FakeAttivitaRepository([
        attivitaDiProva('a1', 'Annaffiare'),
      ]);
      final contenitore = contenitoreDiProva(
        auth: auth,
        profiles: profiles,
        homes: homes,
      );
      final onboarding = contenitore.read(onboardingControllerProvider);

      final dati = (await PrecaricamentoCasa(
        onboarding: onboarding,
        sessione: contenitore.read(sessioneCorrenteProvider.notifier),
        spese: speseRepository,
        attivita: attivitaRepository,
        allegati: (_) => FakeAllegatiRepository(),
      ).carica())!;

      expect(speseRepository.daPagareChiamate, 1);
      expect(attivitaRepository.aperteChiamate, 1);
      expect(dati.spese.caricamento, isFalse);
      expect(dati.attivita.aperte.single.titolo, 'Annaffiare');
      expect(onboarding.step, OnboardingStep.completato);
    },
  );

  test(
    'un errore nei dati della Home non impedisce di completare l’avvio',
    () async {
      final contenitore = contenitoreDiProva(
        auth: FakeAuthRepository(userId: 'u1'),
        profiles: FakeProfileRepository(
          profilo: const Profile(id: 'u1', nome: 'Ada'),
        ),
        homes: FakeHomeRepository(
          casa: const Home(id: 'h1', nome: 'Casa', codiceInvito: 'ABCD2345'),
        ),
      );
      final onboarding = contenitore.read(onboardingControllerProvider);
      final speseRepository = FakeSpeseRepository()
        ..erroreLettura = AppException.nessunaConnessione;
      final attivitaRepository = FakeAttivitaRepository([])
        ..errore = AppException.nessunaConnessione;

      final dati = (await PrecaricamentoCasa(
        onboarding: onboarding,
        sessione: contenitore.read(sessioneCorrenteProvider.notifier),
        spese: speseRepository,
        attivita: attivitaRepository,
        allegati: (_) => FakeAllegatiRepository(),
      ).carica())!;

      expect(dati.spese.errore, 'Nessuna connessione');
      expect(dati.attivita.errore, 'Nessuna connessione');
      expect(onboarding.step, OnboardingStep.completato);
    },
  );

  test('il caricamento lento dell’avatar non trattiene la Home', () async {
    final profiles = FakeProfileRepository(
      profilo: const Profile(id: 'u1', nome: 'Ada', fotoPath: 'u1/avatar.jpg'),
    )..attesaFoto = Completer<void>();
    final contenitore = contenitoreDiProva(
      auth: FakeAuthRepository(userId: 'u1'),
      profiles: profiles,
      homes: FakeHomeRepository(
        casa: const Home(id: 'h1', nome: 'Casa', codiceInvito: 'ABCD2345'),
      ),
    );
    final onboarding = contenitore.read(onboardingControllerProvider);

    final dati = await PrecaricamentoCasa(
      onboarding: onboarding,
      sessione: contenitore.read(sessioneCorrenteProvider.notifier),
      spese: FakeSpeseRepository(),
      attivita: FakeAttivitaRepository([]),
      allegati: (_) => FakeAllegatiRepository(),
    ).carica();

    expect(dati, isNotNull);
    expect(profiles.fotoUrlChiamate, 1);
    profiles.attesaFoto!.complete();
    expect(
      await contenitore
          .read(sessioneCorrenteProvider.notifier)
          .fotoUrl('u1/avatar.jpg'),
      'https://foto.test/u1/avatar.jpg',
    );
    expect(profiles.fotoUrlChiamate, 1);
  });

  test('senza casa non richiede spese né attività', () async {
    final contenitore = contenitoreDiProva(
      auth: FakeAuthRepository(),
      profiles: FakeProfileRepository(),
      homes: FakeHomeRepository(),
    );
    final onboarding = contenitore.read(onboardingControllerProvider);
    final speseRepository = FakeSpeseRepository();
    final attivitaRepository = FakeAttivitaRepository([]);

    final dati = await PrecaricamentoCasa(
      onboarding: onboarding,
      sessione: contenitore.read(sessioneCorrenteProvider.notifier),
      spese: speseRepository,
      attivita: attivitaRepository,
      allegati: (_) => FakeAllegatiRepository(),
    ).carica();

    expect(dati, isNull);
    expect(speseRepository.daPagareChiamate, 0);
    expect(attivitaRepository.aperteChiamate, 0);
  });

  testWidgets('usa un solo controller per dati caricati prima della Home', (
    tester,
  ) async {
    final speseRepository = FakeSpeseRepository();
    final attivitaRepository = FakeAttivitaRepository([]);
    final contenitore = contenitoreDiProva(
      auth: FakeAuthRepository(userId: 'u1'),
      profiles: FakeProfileRepository(
        profilo: const Profile(id: 'u1', nome: 'Ada'),
      ),
      homes: FakeHomeRepository(
        casa: const Home(id: 'h1', nome: 'Casa', codiceInvito: 'ABCD2345'),
      ),
      spese: speseRepository,
      attivita: attivitaRepository,
    );
    final onboarding = contenitore.read(onboardingControllerProvider);

    final dati = (await PrecaricamentoCasa(
      onboarding: onboarding,
      sessione: contenitore.read(sessioneCorrenteProvider.notifier),
      spese: speseRepository,
      attivita: attivitaRepository,
      allegati: (_) => FakeAllegatiRepository(),
    ).carica())!;

    contenitore.read(precaricatiProvider.notifier).imposta(dati);

    await tester.pumpWidget(
      conContenitore(contenitore, const CasaApp(supabaseConfigured: true)),
    );

    await tester.pumpAndSettle();

    expect(speseRepository.daPagareChiamate, 1);
    expect(attivitaRepository.aperteChiamate, 1);

    Future<void> apriAttivita() async {
      await tester.ensureVisible(find.text('Attività'));
      await tester.tap(find.text('Attività'));
      await tester.pumpAndSettle();
    }

    // La prima apertura di Attività usa le attività già caricate…
    await apriAttivita();
    expect(find.byType(ModuloAttivitaPage), findsOneWidget);
    expect(attivitaRepository.aperteChiamate, 1);

    // … le successive le rileggono.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await apriAttivita();
    expect(attivitaRepository.aperteChiamate, 2);
    expect(speseRepository.daPagareChiamate, 1);
  });

  test('i controller precaricati si consegnano una volta sola', () {
    final contenitore = contenitoreDiProva();
    final sessione = contenitore.read(sessioneCorrenteProvider.notifier)
      ..impostaCasaAttiva(
        const Home(id: 'h1', nome: 'Casa', codiceInvito: 'ABCD2345'),
      );
    final dati = DatiCasaPrecaricati(
      homeId: 'h1',
      sessione: 0,
      spese: SpeseController(repository: FakeSpeseRepository(), homeId: 'h1'),
      attivita: AttivitaController(
        repository: FakeAttivitaRepository([]),
        allegati: FakeAllegatiRepository(),
      ),
    );
    addTearDown(dati.spese.dispose);
    addTearDown(dati.attivita.dispose);

    // Un'altra Casa: niente.
    expect(dati.prendiSpese('h2', sessione.attuale), isNull);
    expect(dati.prendiSpese('h1', sessione.attuale), same(dati.spese));
    expect(dati.prendiSpese('h1', sessione.attuale), isNull);
    expect(dati.prendiAttivita('h1', sessione.attuale), same(dati.attivita));
    expect(dati.prendiAttivita('h1', sessione.attuale), isNull);
  });

  test('dopo una nuova sessione i precaricati non si consegnano', () {
    final contenitore = contenitoreDiProva();
    final sessione = contenitore.read(sessioneCorrenteProvider.notifier)
      ..impostaCasaAttiva(
        const Home(id: 'h1', nome: 'Casa', codiceInvito: 'ABCD2345'),
      );
    final dati = DatiCasaPrecaricati(
      homeId: 'h1',
      sessione: 0,
      spese: SpeseController(repository: FakeSpeseRepository(), homeId: 'h1'),
      attivita: AttivitaController(
        repository: FakeAttivitaRepository([]),
        allegati: FakeAllegatiRepository(),
      ),
    );
    addTearDown(dati.spese.dispose);
    addTearDown(dati.attivita.dispose);

    sessione
      ..nuova()
      ..impostaCasaAttiva(
        const Home(id: 'h1', nome: 'Casa', codiceInvito: 'ABCD2345'),
      );
    expect(dati.prendiSpese('h1', sessione.attuale), isNull);
    expect(dati.prendiAttivita('h1', sessione.attuale), isNull);
  });
}
