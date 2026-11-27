import 'package:casa/ui/colori.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'aiuto.dart';

void main() {
  testWidgets('SfondoCasa funziona anche in un MaterialApp senza il nostro tema',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: SfondoCasa(child: Text('ciao'))),
    );
    expect(tester.takeException(), isNull);
    expect(find.text('ciao'), findsOneWidget);
  });

  testWidgets('SuperficieVetro non usa BackdropFilter', (tester) async {
    await mostraNelKit(tester, const SuperficieVetro(child: Text('vetro')));
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('SuperficieVetro con onTap risponde al tocco', (tester) async {
    var toccato = false;
    await mostraNelKit(
      tester,
      SuperficieVetro(onTap: () => toccato = true, child: const Text('tocca')),
    );
    await tester.tap(find.text('tocca'));
    expect(toccato, isTrue);
  });

  testWidgets('TestoSfumato mostra il testo', (tester) async {
    await mostraNelKit(
      tester,
      TestoSfumato(
        'Casa',
        stile: const TextStyle(fontSize: 34),
        sfumatura: CasaColori.scuro.sfumaturaTotale,
      ),
    );
    expect(find.text('Casa'), findsOneWidget);
    expect(find.byType(ShaderMask), findsOneWidget);
  });

  testWidgets('EtichettaPulsante occupata: caricamento ed etichetta per lo '
      'screen reader', (tester) async {
    await mostraNelKit(
      tester,
      FilledButton(
        onPressed: null,
        child: const EtichettaPulsante(testo: 'Registrati', occupato: true),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel('Registrati'), findsOneWidget);
    expect(find.text('Registrati'), findsNothing);
  });

  testWidgets('EtichettaPulsante libera mostra il testo', (tester) async {
    await mostraNelKit(
      tester,
      FilledButton(
        onPressed: () {},
        child: const EtichettaPulsante(testo: 'Registrati'),
      ),
    );
    expect(find.text('Registrati'), findsOneWidget);
  });

  testWidgets('stileDistruttivo: sfondo errore', (tester) async {
    late ButtonStyle stile;
    await mostraNelKit(
      tester,
      Builder(
        builder: (context) {
          stile = stileDistruttivo(context);
          return const SizedBox();
        },
      ),
    );
    expect(stile.backgroundColor!.resolve({}), CasaColori.scuro.errore);
    expect(stile.foregroundColor!.resolve({}), CasaColori.scuro.suPrimario);
  });

  testWidgets('PulsanteCerchio: area di 48 e tooltip', (tester) async {
    var toccato = false;
    await mostraNelKit(
      tester,
      Center(
        child: PulsanteCerchio(
          icona: Icons.settings_rounded,
          etichetta: 'Impostazioni',
          onPressed: () => toccato = true,
        ),
      ),
    );
    final misura = tester.getSize(find.byType(PulsanteCerchio));
    expect(misura.width, greaterThanOrEqualTo(48));
    expect(misura.height, greaterThanOrEqualTo(48));
    expect(find.byTooltip('Impostazioni'), findsOneWidget);
    await tester.tap(find.byType(PulsanteCerchio));
    expect(toccato, isTrue);
  });

  testWidgets('AvatarCasa senza foto mostra l\'iniziale', (tester) async {
    await mostraNelKit(tester, const AvatarCasa(nome: 'danila'));
    expect(find.text('D'), findsOneWidget);
    expect(find.bySemanticsLabel('Foto di danila'), findsOneWidget);
  });

  testWidgets('AvatarCasa con il nome vuoto mostra ?', (tester) async {
    await mostraNelKit(tester, const AvatarCasa(nome: ''));
    expect(find.text('?'), findsOneWidget);
  });

  testWidgets('AvatarCasa ha la dimensione richiesta', (tester) async {
    await mostraNelKit(
      tester,
      const Center(child: AvatarCasa(nome: 'D', dimensione: 72)),
    );
    expect(tester.getSize(find.byType(AvatarCasa)), const Size(72, 72));
  });

  testWidgets('ChipCasa errore: testo bianco su errore', (tester) async {
    await mostraNelKit(
      tester,
      const ChipCasa('Scaduta', variante: VarianteChip.errore),
    );
    final testo = tester.widget<Text>(find.text('Scaduta'));
    expect(testo.style!.color, CasaColori.scuro.suPrimario);
  });

  testWidgets('ChipCasa successo: testo in successo', (tester) async {
    await mostraNelKit(
      tester,
      const ChipCasa('Tutto pagato', variante: VarianteChip.successo),
      luminosita: Brightness.light,
    );
    final testo = tester.widget<Text>(find.text('Tutto pagato'));
    expect(testo.style!.color, CasaColori.chiaro.successo);
  });

  testWidgets('StatoVuoto con azione chiama onAzione', (tester) async {
    var toccato = false;
    await mostraNelKit(
      tester,
      StatoVuoto(
        icona: Icons.euro_rounded,
        frase: 'Nessuna spesa da pagare',
        azione: 'Aggiungi spesa',
        onAzione: () => toccato = true,
      ),
    );
    expect(find.text('Nessuna spesa da pagare'), findsOneWidget);
    await tester.tap(find.text('Aggiungi spesa'));
    expect(toccato, isTrue);
  });

  testWidgets('Scheletro è escluso dallo screen reader', (tester) async {
    await mostraNelKit(tester, const Scheletro(altezza: 40));
    expect(find.byType(ExcludeSemantics), findsWidgets);
  });

  testWidgets('BannerConnessione dice "Nessuna connessione"', (tester) async {
    await mostraNelKit(tester, const BannerConnessione());
    expect(find.text('Nessuna connessione'), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);
  });
}
