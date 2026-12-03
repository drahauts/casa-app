import 'dart:async';
import 'dart:typed_data';

import 'package:casa/auth/auth_repository.dart';
import 'package:casa/core/app_exception.dart';
import 'package:casa/home/home.dart';
import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/profile/profile.dart';
import 'package:casa/sessione/sessione.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeProfileRepository profiles;
  late FakeHomeRepository homes;
  late ProviderContainer contenitore;

  const danila = Profile(id: 'u1', nome: 'Danila');
  const casaRossi = Home(
    id: 'h1',
    nome: 'Casa Rossi',
    codiceInvito: 'ABCD2345',
  );

  /// Profilo, Casa attiva e numero di sessione stanno nella sessione.
  SessioneCorrente sessioneCorrente() =>
      contenitore.read(sessioneCorrenteProvider.notifier);
  Sessione sessione() => contenitore.read(sessioneCorrenteProvider);

  OnboardingController crea() => OnboardingController(
    auth: auth,
    profiles: profiles,
    homes: homes,
    sessione: sessioneCorrente(),
  );

  setUp(() {
    auth = FakeAuthRepository();
    profiles = FakeProfileRepository();
    homes = FakeHomeRepository();
    contenitore = contenitoreDiProva(profiles: profiles);
  });

  test('prima di avvia il passo è caricamento', () {
    expect(crea().step, OnboardingStep.caricamento);
  });

  test('avvia senza utente → benvenuto', () async {
    final c = crea();
    await c.avvia();
    expect(c.step, OnboardingStep.benvenuto);
  });

  test('avvia con utente senza profilo → nome', () async {
    auth.userId = 'u1';
    final c = crea();
    await c.avvia();
    expect(c.step, OnboardingStep.nome);
  });

  test('avvia con profilo senza casa → casa', () async {
    auth.userId = 'u1';
    profiles.profilo = danila;
    final c = crea();
    await c.avvia();
    expect(c.step, OnboardingStep.casa);
    expect(sessione().profilo?.nome, 'Danila');
  });

  test('avvia con profilo e casa → completato', () async {
    auth.userId = 'u1';
    profiles.profilo = danila;
    homes.casa = casaRossi;
    final c = crea();
    await c.avvia();
    expect(c.step, OnboardingStep.completato);
    expect(sessione().casaAttiva?.codiceInvito, 'ABCD2345');
  });

  test('precarica e riusa l’URL firmato dell’avatar', () async {
    auth.userId = 'u1';
    profiles.profilo = const Profile(
      id: 'u1',
      nome: 'Danila',
      fotoPath: 'u1/avatar.jpg',
    );
    homes.casa = casaRossi;
    final c = crea();
    await c.avvia();

    await sessioneCorrente().precaricaFotoProfilo();
    final url = await sessioneCorrente().fotoUrl('u1/avatar.jpg');

    expect(url, 'https://foto.test/u1/avatar.jpg');
    expect(profiles.fotoUrlChiamate, 1);
  });

  test('esci invalida la sessione associata ai dati precaricati', () async {
    auth.userId = 'u1';
    profiles.profilo = danila;
    homes.casa = casaRossi;
    final c = crea();
    await c.avvia();
    final sessionePrecedente = sessione().numero;

    await c.esci();

    expect(sessione().numero, greaterThan(sessionePrecedente));
  });

  test(
    'avvia con errore di rete → errore impostato e occupato false',
    () async {
      auth.userId = 'u1';
      profiles.erroreLettura = AppException.nessunaConnessione;
      final c = crea();
      await c.avvia();
      expect(c.errore, 'Nessuna connessione');
      expect(c.occupato, isFalse);
    },
  );

  test(
    'una lettura del profilo bloccata termina con errore di connessione',
    () async {
      auth.userId = 'u1';
      profiles.attesaLettura = Completer<void>();
      final c = OnboardingController(
        auth: auth,
        profiles: profiles,
        homes: homes,
        sessione: sessioneCorrente(),

        timeoutLettura: const Duration(milliseconds: 1),
      );

      await c.avvia();

      expect(c.errore, 'Nessuna connessione');
      expect(c.occupato, isFalse);
      profiles.attesaLettura!.complete();
    },
  );

  test('vaiAdAccount → account', () async {
    final c = crea();
    await c.avvia();
    c.vaiAdAccount();
    expect(c.step, OnboardingStep.account);
  });

  test(
    'un accesso Google ritrova profilo e casa dello stesso utente',
    () async {
      final c = crea();
      await c.avvia();
      profiles.profilo = danila;
      homes.casa = casaRossi;
      c.vaiAdAccount();
      await c.accediCon(ProviderSocial.google);
      expect(c.step, OnboardingStep.completato);
      expect(sessione().casaAttiva, casaRossi);
      expect(sessione().numero, 1);
    },
  );

  test('un accesso Apple senza profilo riparte dal nome', () async {
    final c = crea();
    await c.avvia();
    c.vaiARegistrazione();
    await c.accediCon(ProviderSocial.apple);
    expect(c.step, OnboardingStep.nome);
  });

  test('aprire il browser non equivale a ricevere una sessione', () async {
    final c = crea();
    await c.avvia();
    c.vaiAdAccount();
    auth.esitoSocial = EsitoSocial.trasferitoAlBrowser;
    await c.accediCon(ProviderSocial.google);
    expect(c.step, OnboardingStep.account);

    auth.userId = danila.id;
    profiles.profilo = danila;
    auth.notifica(EventoAuth.accesso);
    await Future<void>.delayed(Duration.zero);
    expect(c.step, OnboardingStep.casa);
  });

  test('annullare il provider lascia aperto il login senza errori', () async {
    final c = crea();
    await c.avvia();
    c.vaiAdAccount();
    auth.esitoSocial = EsitoSocial.annullato;
    await c.accediCon(ProviderSocial.google);
    expect(c.step, OnboardingStep.account);
    expect(c.occupato, isFalse);
    expect(c.errore, isNull);
    expect(auth.userId, isNull);
  });

  test(
    'un errore del provider riabilita il form e mostra il messaggio',
    () async {
      final c = crea();
      await c.avvia();
      c.vaiARegistrazione();
      auth.errore = AppException.nessunaConnessione;
      await c.accediCon(ProviderSocial.apple);
      expect(c.step, OnboardingStep.registrazione);
      expect(c.occupato, isFalse);
      expect(c.errore, AppException.nessunaConnessione.messaggio);
    },
  );

  test('registrazione senza sessione torna al login con un avviso', () async {
    final c = crea();
    await c.avvia();
    c.vaiARegistrazione();
    auth.confermaEmailRichiesta = true;
    await c.registrati('a@b.it', 'password1');
    expect(c.step, OnboardingStep.account);
    expect(c.avviso, contains('confermare'));
    expect(sessione().profilo, isNull);
  });

  test('richiedere il link non crea una sessione', () async {
    final c = crea();
    await c.avvia();
    c.vaiARecupero('a@b.it');
    await c.inviaLinkRecupero(' a@b.it ');
    expect(auth.emailRecupero, 'a@b.it');
    expect(c.step, OnboardingStep.recupero);
    expect(c.avviso, startsWith('Se l’indirizzo'));
    expect(auth.userId, isNull);
  });

  test(
    'il callback di recupero apre la nuova password anche con casa già pronta',
    () async {
      final c = crea();
      await c.avvia();
      profiles.profilo = danila;
      homes.casa = casaRossi;
      auth.userId = danila.id;
      auth.recuperoInCorso = true;
      auth.notifica(EventoAuth.recupero);
      await Future<void>.delayed(Duration.zero);
      expect(c.step, OnboardingStep.nuovaPassword);
      await c.aggiornaPassword('password2');
      expect(auth.nuovaPassword, 'password2');
      expect(c.step, OnboardingStep.completato);
    },
  );

  test('la sessione di recupero riapre il form dopo un riavvio', () async {
    auth.userId = danila.id;
    auth.recuperoInCorso = true;
    final c = crea();
    await c.avvia();
    expect(c.step, OnboardingStep.nuovaPassword);
    expect(homes.getMineChiamate, 0);
  });

  test('registrati ok → nome', () async {
    final c = crea();
    await c.avvia();
    c.vaiAdAccount();
    await c.registrati('a@b.it', 'password1');
    expect(auth.signUpChiamate, 1);
    expect(c.step, OnboardingStep.nome);
  });

  test('accedi ok con profilo e casa già esistenti → completato', () async {
    profiles.profilo = danila;
    homes.casa = casaRossi;
    final c = crea();
    await c.avvia();
    c.vaiAdAccount();
    await c.accedi('a@b.it', 'password1');
    expect(auth.signInChiamate, 1);
    expect(c.step, OnboardingStep.completato);
  });

  test(
    'registrati con errore → errore impostato, passo invariato, occupato false',
    () async {
      auth.errore = const AppException(
        'Esiste già un account con questa email',
      );
      final c = crea();
      await c.avvia();
      c.vaiAdAccount();
      await c.registrati('a@b.it', 'password1');
      expect(c.errore, 'Esiste già un account con questa email');
      expect(c.step, OnboardingStep.account);
      expect(c.occupato, isFalse);
    },
  );

  test(
    'un errore che non è AppException mostra il messaggio generico',
    () async {
      auth.errore = StateError('boom');
      final c = crea();
      await c.avvia();
      c.vaiAdAccount();
      await c.accedi('a@b.it', 'password1');
      expect(c.errore, 'Qualcosa è andato storto, riprova');
      expect(c.step, OnboardingStep.account);
    },
  );

  test('mentre la richiesta è in corso occupato è true', () async {
    final c = crea();
    await c.avvia();
    c.vaiAdAccount();
    auth.attesa = Completer<void>();
    final richiesta = c.registrati('a@b.it', 'password1');
    expect(c.occupato, isTrue);
    auth.attesa!.complete();
    await richiesta;
    expect(c.occupato, isFalse);
  });

  test('impostaNome → foto, saveMine non chiamato', () async {
    auth.userId = 'u1';
    final c = crea();
    await c.avvia();
    c.impostaNome('Danila');
    expect(c.step, OnboardingStep.foto);
    expect(c.nomeInBozza, 'Danila');
    expect(profiles.saveMineChiamate, 0);
  });

  test(
    'salvaProfilo → casa, saveMine chiamato una volta con il nome in bozza',
    () async {
      auth.userId = 'u1';
      final c = crea();
      await c.avvia();
      c.impostaNome('Danila');
      final foto = Uint8List.fromList([1, 2, 3]);
      await c.salvaProfilo(foto: foto, estensioneFoto: 'jpg');
      expect(profiles.saveMineChiamate, 1);
      expect(profiles.ultimoNome, 'Danila');
      expect(profiles.ultimaFoto, foto);
      expect(profiles.ultimaEstensione, 'jpg');
      expect(c.step, OnboardingStep.casa);
      expect(sessione().profilo?.nome, 'Danila');
    },
  );

  test('creaCasa → completato con la casa nuova', () async {
    auth.userId = 'u1';
    profiles.profilo = danila;
    final c = crea();
    await c.avvia();
    await c.creaCasa('Casa Rossi');
    expect(homes.ultimoNome, 'Casa Rossi');
    expect(c.step, OnboardingStep.completato);
    expect(sessione().casaAttiva?.nome, 'Casa Rossi');
  });

  test(
    'creaCasa chiamato due volte di seguito → una sola chiamata al repository',
    () async {
      auth.userId = 'u1';
      profiles.profilo = danila;
      final c = crea();
      await c.avvia();
      await Future.wait([c.creaCasa('Casa Rossi'), c.creaCasa('Casa Rossi')]);
      expect(homes.createChiamate, 1);
    },
  );

  test('entraConCodice con AppException(Codice non valido) → errore, resta su casa', () async {
    auth.userId = 'u1';
    profiles.profilo = danila;
    final c = crea();
    await c.avvia();
    homes.errore = const AppException('Codice non valido');
    await c.entraConCodice('ZZZZ2222');
    expect(c.errore, 'Codice non valido');
    expect(c.step, OnboardingStep.casa);
    expect(c.occupato, isFalse);
  });

  test('entraConCodice ok → completato', () async {
    auth.userId = 'u1';
    profiles.profilo = danila;
    final c = crea();
    await c.avvia();
    await c.entraConCodice('ABCD2345');
    expect(homes.ultimoCodice, 'ABCD2345');
    expect(c.step, OnboardingStep.completato);
  });

  test("un'operazione riuscita cancella l'errore precedente", () async {
    auth.userId = 'u1';
    profiles.profilo = danila;
    final c = crea();
    await c.avvia();
    homes.errore = const AppException('Codice non valido');
    await c.entraConCodice('ZZZZ2222');
    homes.errore = null;
    await c.entraConCodice('ABCD2345');
    expect(c.errore, isNull);
  });

  group('dopo una scrittura riuscita non si resta bloccati se la rilettura fallisce', () {
    test(
      'creaCasa ok, rete persa subito dopo → completato con la casa creata',
      () async {
        auth.userId = 'u1';
        profiles.profilo = danila;
        final c = crea();
        await c.avvia();
        homes.erroreLettura = AppException.nessunaConnessione;

        await c.creaCasa('Casa Rossi');

        expect(c.errore, isNull);
        expect(c.step, OnboardingStep.completato);
        expect(sessione().casaAttiva?.nome, 'Casa Rossi');
      },
    );

    test('entraConCodice ok, rete persa subito dopo → completato', () async {
      auth.userId = 'u1';
      profiles.profilo = danila;
      final c = crea();
      await c.avvia();
      homes.erroreLettura = AppException.nessunaConnessione;

      await c.entraConCodice('ABCD2345');

      expect(c.errore, isNull);
      expect(c.step, OnboardingStep.completato);
      expect(sessione().casaAttiva?.codiceInvito, 'ABCD2345');
    });

    test('registrati ok, rete persa subito dopo → nome', () async {
      final c = crea();
      await c.avvia();
      c.vaiAdAccount();
      profiles.erroreLettura = AppException.nessunaConnessione;

      await c.registrati('a@b.it', 'password1');

      expect(c.errore, isNull);
      expect(c.step, OnboardingStep.nome);
    });

    test(
      '"Fai già parte di una casa" sul passo casa → ricarica e va alla Home',
      () async {
        // La casa è stata creata, ma la risposta si è persa: il tentativo
        // successivo riceve HAI_GIA_UNA_CASA.
        auth.userId = 'u1';
        profiles.profilo = danila;
        final c = crea();
        await c.avvia();
        homes.casa = casaRossi;
        homes.errore = AppException.giaInUnaCasa;

        await c.creaCasa('Casa Rossi');

        expect(c.errore, isNull);
        expect(c.step, OnboardingStep.completato);
        expect(sessione().casaAttiva?.nome, 'Casa Rossi');
      },
    );
  });

  test('esci → benvenuto, profilo e casa null', () async {
    auth.userId = 'u1';
    profiles.profilo = danila;
    homes.casa = casaRossi;
    final c = crea();
    await c.avvia();
    await c.esci();
    expect(auth.signOutChiamate, 1);
    expect(c.step, OnboardingStep.benvenuto);
    expect(sessione().profilo, isNull);
    expect(sessione().casaAttiva, isNull);
  });

  test('il controller avvisa chi lo ascolta quando cambia', () async {
    final c = crea();
    var avvisi = 0;
    c.addListener(() => avvisi++);
    await c.avvia();
    expect(avvisi, greaterThan(0));
  });
}
