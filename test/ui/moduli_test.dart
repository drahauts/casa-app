import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'aiuto.dart';

void main() {
  setUpAll(preparaFormati);

  testWidgets('CampoImporto accetta solo cifre, punto e virgola e mostra €', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await mostraNelKit(
      tester,
      Padding(
        padding: const EdgeInsets.all(16),
        child: CampoImporto(controller: controller),
      ),
    );
    await tester.enterText(find.byType(TextField), 'abc12,5');
    expect(controller.text, '12,5');
    expect(leggiImporto(controller.text), 12.5);
    expect(find.text('€'), findsOneWidget);
    expect(find.text('Importo'), findsOneWidget);
  });

  testWidgets('scegliData apre il calendario in italiano', (tester) async {
    DateTime? scelta;
    await mostraNelKit(
      tester,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => scelta = await scegliData(
            context,
            iniziale: DateTime(2026, 11, 25),
          ),
          child: const Text('apri'),
        ),
      ),
    );
    await tester.tap(find.text('apri'));
    await tester.pumpAndSettle();
    expect(find.text('novembre 2026'), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(scelta, DateTime(2026, 11, 25));
  });

  testWidgets(
    'SelettoreCategoria: 8 pastiglie, il tocco su Luce sceglie luce',
    (tester) async {
      CategoriaSpesa? scelta;
      await mostraNelKit(
        tester,
        SingleChildScrollView(
          child: SelettoreCategoria(
            selezionata: CategoriaSpesa.affitto,
            onScelta: (c) => scelta = c,
          ),
        ),
      );
      for (final c in CategoriaSpesa.values) {
        expect(find.text(c.etichetta), findsOneWidget);
      }
      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      await tester.tap(find.text('Luce'));
      expect(scelta, CategoriaSpesa.luce);
    },
  );

  testWidgets('AnteprimaAllegato di un PDF mostra icona e nome', (
    tester,
  ) async {
    await mostraNelKit(
      tester,
      const Center(child: AnteprimaAllegato(nomeFile: 'bolletta.pdf')),
    );
    expect(find.byIcon(Icons.picture_as_pdf_rounded), findsOneWidget);
    expect(find.text('bolletta.pdf'), findsOneWidget);
    expect(tester.getSize(find.byType(AnteprimaAllegato)), const Size(72, 72));
  });

  testWidgets('PulsanteAggiungiAllegato: 72×72 e "Aggiungi allegato"', (
    tester,
  ) async {
    var premuto = false;
    await mostraNelKit(
      tester,
      Center(child: PulsanteAggiungiAllegato(onPressed: () => premuto = true)),
    );
    expect(
      tester.getSize(find.byType(PulsanteAggiungiAllegato)),
      const Size(72, 72),
    );
    expect(find.bySemanticsLabel('Aggiungi allegato'), findsOneWidget);
    await tester.tap(find.byType(PulsanteAggiungiAllegato));
    expect(premuto, isTrue);
  });

  testWidgets('CollegamentoSpesaAttivita al tocco chiama onTap', (
    tester,
  ) async {
    var toccato = false;
    await mostraNelKit(
      tester,
      CollegamentoSpesaAttivita(
        titolo: 'Riparare il rubinetto',
        onTap: () => toccato = true,
      ),
    );
    expect(find.byIcon(Icons.link_rounded), findsOneWidget);
    await tester.tap(find.text('Riparare il rubinetto'));
    expect(toccato, isTrue);
  });
}
