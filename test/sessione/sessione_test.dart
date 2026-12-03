import 'package:casa/attivita/attivita_controller.dart';
import 'package:casa/avvio/precaricamento_casa.dart';
import 'package:casa/home/home.dart';
import 'package:casa/profile/profile.dart';
import 'package:casa/sessione/sessione.dart';
import 'package:casa/spese/spese_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';

void main() {
  const danila = Profile(id: 'u1', nome: 'Danila', fotoPath: 'u1/a.jpg');
  const casaRossi = Home(id: 'h1', nome: 'Casa Rossi', codiceInvito: 'AB');
  const casaBianchi = Home(id: 'h2', nome: 'Casa Bianchi', codiceInvito: 'CD');

  late FakeProfileRepository profili;
  late ProviderContainer contenitore;

  SessioneCorrente servizio() =>
      contenitore.read(sessioneCorrenteProvider.notifier);
  Sessione stato() => contenitore.read(sessioneCorrenteProvider);

  setUp(() {
    profili = FakeProfileRepository();
    contenitore = contenitoreDiProva(profiles: profili);
  });

  test('parte vuota, senza profilo né Casa attiva', () {
    expect(stato(), const Sessione());
    expect(stato().casaAttiva, isNull);
  });

  test('profilo e Casa attiva si impostano separatamente', () {
    servizio()
      ..impostaProfilo(danila)
      ..impostaCasaAttiva(casaRossi);
    expect(stato().profilo, danila);
    expect(stato().casaAttiva, casaRossi);

    // Cambiare Casa attiva non tocca il profilo (P3: le Case possono essere più d'una).
    servizio().impostaCasaAttiva(casaBianchi);
    expect(stato().profilo, danila);
    expect(stato().casaAttiva, casaBianchi);
  });

  test('una nuova sessione cambia numero e dimentica profilo e Casa', () {
    servizio()
      ..impostaProfilo(danila)
      ..impostaCasaAttiva(casaRossi)
      ..nuova();
    expect(stato().numero, 1);
    expect(stato().profilo, isNull);
    expect(stato().casaAttiva, isNull);
  });

  test('svuota toglie profilo e Casa ma resta nella stessa sessione', () {
    servizio()
      ..nuova()
      ..impostaProfilo(danila)
      ..impostaCasaAttiva(casaRossi)
      ..svuota();
    expect(stato(), const Sessione(numero: 1));
  });

  test('chi ascolta viene avvisato quando cambia la Casa attiva', () {
    final case_ = <String?>[];
    contenitore.listen(
      sessioneCorrenteProvider.select((s) => s.casaAttiva?.id),
      (_, id) => case_.add(id),
    );
    servizio().impostaCasaAttiva(casaRossi);
    servizio().impostaCasaAttiva(casaBianchi);
    expect(case_, ['h1', 'h2']);
  });

  test('l’URL della foto si riusa, ma non dopo una nuova sessione', () async {
    servizio().impostaProfilo(danila);
    await servizio().precaricaFotoProfilo();
    expect(await servizio().fotoUrl('u1/a.jpg'), 'https://foto.test/u1/a.jpg');
    expect(profili.fotoUrlChiamate, 1);

    servizio().nuova();
    await servizio().fotoUrl('u1/a.jpg');
    expect(profili.fotoUrlChiamate, 2);
  });

  test('i dati precaricati si dimenticano al cambio di sessione (P7)', () {
    final spese = SpeseController(
      repository: FakeSpeseRepository(),
      homeId: 'h1',
    );
    final attivita = AttivitaController(
      repository: FakeAttivitaRepository([]),
      allegati: FakeAllegatiRepository(),
    );
    addTearDown(spese.dispose);
    addTearDown(attivita.dispose);
    final precaricati = DatiCasaPrecaricati(
      homeId: 'h1',
      sessione: 0,
      spese: spese,
      attivita: attivita,
    );
    servizio().impostaCasaAttiva(casaRossi);
    contenitore.read(precaricatiProvider.notifier).imposta(precaricati);
    expect(precaricati.valgonoPer(stato()), isTrue);

    servizio().nuova();
    expect(contenitore.read(precaricatiProvider), isNull);
    expect(precaricati.valgonoPer(stato()), isFalse);
  });
}
