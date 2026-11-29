import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'aiuto.dart';

void main() {
  testWidgets('IntestazioneCasa: Indietro chiama onIndietro', (tester) async {
    var indietro = false;
    await mostraNelKit(
      tester,
      IntestazioneCasa(
        titolo: 'Nuova spesa',
        onIndietro: () => indietro = true,
        azione: TextButton(onPressed: () {}, child: const Text('Salva')),
      ),
    );
    expect(find.text('Nuova spesa'), findsOneWidget);
    expect(find.text('Salva'), findsOneWidget);
    await tester.tap(find.byTooltip('Indietro'));
    expect(indietro, isTrue);
  });

  testWidgets('IntestazioneCasa senza onIndietro non ha la freccia', (
    tester,
  ) async {
    await mostraNelKit(tester, const IntestazioneCasa(titolo: 'Titolo'));
    expect(find.byTooltip('Indietro'), findsNothing);
  });

  testWidgets('IndicatorePassi si legge "Passo 2 di 4"', (tester) async {
    await mostraNelKit(tester, const IndicatorePassi(totale: 4, attivo: 1));
    expect(find.bySemanticsLabel('Passo 2 di 4'), findsOneWidget);
  });

  testWidgets('RigaImpostazione con uno Switch', (tester) async {
    var acceso = false;
    await mostraNelKit(
      tester,
      StatefulBuilder(
        builder: (context, setState) => RigaImpostazione(
          icona: Icons.face_rounded,
          testo: 'Face ID',
          finale: Switch(
            value: acceso,
            onChanged: (v) => setState(() => acceso = v),
          ),
        ),
      ),
    );
    expect(find.text('Face ID'), findsOneWidget);
    await tester.tap(find.byType(Switch));
    await tester.pump();
    expect(acceso, isTrue);
  });

  testWidgets('RigaImpostazione con onTap mostra la freccia', (tester) async {
    var toccata = false;
    await mostraNelKit(
      tester,
      RigaImpostazione(
        icona: Icons.home_rounded,
        testo: 'Casa',
        valore: 'Casa Rossi',
        onTap: () => toccata = true,
      ),
    );
    expect(find.text('Casa Rossi'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    await tester.tap(find.text('Casa'));
    expect(toccata, isTrue);
  });

  testWidgets('CardCodiceInvito: "Codice invito: ABCD2345" e Copia', (
    tester,
  ) async {
    var copiato = false;
    await mostraNelKit(
      tester,
      CardCodiceInvito(codice: 'ABCD2345', onCopia: () => copiato = true),
    );
    expect(find.text('Codice invito: ABCD2345'), findsOneWidget);
    await tester.tap(find.text('Codice invito: ABCD2345'));
    expect(copiato, isTrue);
  });

  testWidgets('CardCodiceInvito senza onRigenera non mostra Rigenera', (
    tester,
  ) async {
    await mostraNelKit(
      tester,
      CardCodiceInvito(codice: 'ABCD2345', onCopia: () {}),
    );
    expect(find.text('Rigenera'), findsNothing);
  });

  testWidgets('CardCodiceInvito con onRigenera mostra Rigenera', (
    tester,
  ) async {
    var rigenerato = false;
    await mostraNelKit(
      tester,
      CardCodiceInvito(
        codice: 'ABCD2345',
        onCopia: () {},
        onRigenera: () => rigenerato = true,
      ),
    );
    await tester.tap(find.text('Rigenera'));
    expect(rigenerato, isTrue);
  });

  Future<bool?> apriDialogo(WidgetTester tester, String tocca) async {
    bool? risposta;
    await mostraNelKit(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => risposta = await mostraDialogoConferma(
            context,
            titolo: 'Uscire dalla casa?',
            frase: 'Non vedrai più le spese della casa.',
            azione: 'Esci dalla casa',
            distruttiva: true,
          ),
          child: const Text('apri'),
        ),
      ),
    );
    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();
    expect(find.text('Uscire dalla casa?'), findsOneWidget);
    await tester.tap(find.text(tocca));
    await tester.pumpAndSettle();
    return risposta;
  }

  testWidgets('DialogoConferma: Annulla → false', (tester) async {
    expect(await apriDialogo(tester, 'Annulla'), isFalse);
  });

  testWidgets('DialogoConferma: azione → true', (tester) async {
    expect(await apriDialogo(tester, 'Esci dalla casa'), isTrue);
  });

  testWidgets('DialogoConferma distruttivo: pulsante in errore', (
    tester,
  ) async {
    await mostraNelKit(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => mostraDialogoConferma(
            context,
            titolo: 'Eliminare?',
            frase: 'Non si può annullare.',
            azione: 'Elimina',
            distruttiva: true,
          ),
          child: const Text('apri'),
        ),
      ),
    );
    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();
    final pulsante = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Elimina'),
    );
    expect(
      pulsante.style!.backgroundColor!.resolve({}),
      CasaColori.scuro.errore,
    );
  });
}
