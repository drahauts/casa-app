import 'package:casa/attivita/attivita.dart';
import 'package:casa/collegamento/scegli_attivita.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../ui/aiuto.dart';

void main() {
  late ({Attivita? attivita})? scelta;
  var chiuso = false;

  final aperta = attivitaDiProva('a', 'Riparare il rubinetto');
  final fatta = Attivita(
    id: 'f',
    titolo: 'Cambiare la guarnizione',
    fattaIl: DateTime(2026, 11, 3),
    creataIl: DateTime(2026, 11, 1),
  );

  Future<void> apri(WidgetTester tester) async {
    chiuso = false;
    await mostraNelKit(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async {
            scelta = await scegliAttivita(context, attivita: [aperta, fatta]);
            chiuso = true;
          },
          child: const Text('scegli'),
        ),
      ),
    );
    await tester.tap(find.text('scegli'));
    await tester.pumpAndSettle();
  }

  testWidgets('mostra "Nessuna", le aperte e le fatte', (tester) async {
    await apri(tester);
    expect(find.text("Collega a un'attività"), findsOneWidget);
    expect(find.text('Nessuna'), findsOneWidget);
    expect(find.text('Riparare il rubinetto'), findsOneWidget);
    expect(find.text('Cambiare la guarnizione'), findsOneWidget);
    expect(find.text('Fatta'), findsOneWidget);
  });

  testWidgets('"Nessuna" restituisce (attivita: null)', (tester) async {
    await apri(tester);
    await tester.tap(find.text('Nessuna'));
    await tester.pumpAndSettle();
    expect(chiuso, isTrue);
    expect(scelta, isNotNull);
    expect(scelta!.attivita, isNull);
  });

  testWidgets('toccando un\'attività restituisce quella', (tester) async {
    await apri(tester);
    await tester.tap(find.text('Riparare il rubinetto'));
    await tester.pumpAndSettle();
    expect(scelta!.attivita?.id, 'a');
  });
}
