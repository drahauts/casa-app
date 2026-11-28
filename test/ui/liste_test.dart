import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'aiuto.dart';

void main() {
  setUpAll(preparaFormati);

  testWidgets(
    'QuadratinoCategoria: illustrazione e nome per lo screen reader',
    (tester) async {
      await mostraNelKit(
        tester,
        const QuadratinoCategoria(CategoriaSpesa.internet),
      );
      // Internet ha il PNG del Wi‑Fi al posto dell'icona.
      expect(
        find.byWidgetPredicate(
          (w) => w is ImmagineIcona && w.percorso == Immagini.wifi,
        ),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.wifi_rounded), findsNothing);
      expect(find.bySemanticsLabel('Internet'), findsOneWidget);
    },
  );

  testWidgets('RigaSpesa da pagare: data breve e importo', (tester) async {
    var toccata = false;
    await mostraNelKit(
      tester,
      RigaSpesa(
        categoria: CategoriaSpesa.affitto,
        titolo: 'Affitto',
        importo: 850,
        data: DateTime(2026, 12, 1),
        onTap: () => toccata = true,
      ),
    );
    expect(find.text('1 dic'), findsOneWidget);
    expect(find.text('850,00 €'), findsOneWidget);
    await tester.tap(find.text('Affitto'));
    expect(toccata, isTrue);
  });

  testWidgets('RigaSpesa stimata: ~ e · stimato', (tester) async {
    await mostraNelKit(
      tester,
      RigaSpesa(
        categoria: CategoriaSpesa.luce,
        titolo: 'Luce',
        importo: 84,
        data: DateTime(2026, 12, 1),
        stimata: true,
      ),
    );
    expect(find.text('~84,00 €'), findsOneWidget);
    expect(find.text('1 dic · stimato'), findsOneWidget);
  });

  testWidgets('RigaSpesa scaduta si capisce anche senza colore', (
    tester,
  ) async {
    await mostraNelKit(
      tester,
      RigaSpesa(
        categoria: CategoriaSpesa.condominio,
        titolo: 'Condominio',
        importo: 120,
        data: DateTime(2026, 11, 25),
        stato: StatoSpesa.scaduta,
      ),
    );
    final testo = tester.widget<Text>(find.text('Scaduta il 25 nov'));
    expect(testo.style!.color, CasaColori.scuro.erroreTesto);
    expect(testo.style!.fontWeight, FontWeight.w600);
  });

  testWidgets('RigaSpesa pagata: spunta e chi ha pagato', (tester) async {
    await mostraNelKit(
      tester,
      RigaSpesa(
        categoria: CategoriaSpesa.gas,
        titolo: 'Gas',
        importo: 60,
        data: DateTime(2026, 11, 3),
        stato: StatoSpesa.pagata,
        pagataDa: 'Danila',
      ),
    );
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.text('Pagata il 3 nov da Danila'), findsOneWidget);
  });

  testWidgets('RigaSpesa pagata senza nome: solo la data', (tester) async {
    await mostraNelKit(
      tester,
      RigaSpesa(
        categoria: CategoriaSpesa.gas,
        titolo: 'Gas',
        importo: 60,
        data: DateTime(2026, 11, 3),
        stato: StatoSpesa.pagata,
      ),
    );
    expect(find.text('Pagata il 3 nov'), findsOneWidget);
  });

  testWidgets('RigaAttivita: la casella chiama onFatta, il titolo onTap', (
    tester,
  ) async {
    var fatta = false;
    var aperta = false;
    await mostraNelKit(
      tester,
      RigaAttivita(
        titolo: 'Riparare il rubinetto',
        scadenza: DateTime(2026, 11, 30),
        onFatta: () => fatta = true,
        onTap: () => aperta = true,
      ),
    );
    expect(find.text('30 nov'), findsOneWidget);
    await tester.tap(
      find.bySemanticsLabel('Segna come fatta: Riparare il rubinetto'),
    );
    expect(fatta, isTrue);
    expect(aperta, isFalse);
    await tester.tap(find.text('Riparare il rubinetto'));
    expect(aperta, isTrue);
  });

  testWidgets('RigaAttivita: la casella ha un\'area di almeno 48', (
    tester,
  ) async {
    await mostraNelKit(tester, RigaAttivita(titolo: 'Spesa', onFatta: () {}));
    final area = tester.getSize(find.byKey(const Key('casella-attivita')));
    expect(area.width, greaterThanOrEqualTo(48));
    expect(area.height, greaterThanOrEqualTo(48));
  });

  testWidgets('RigaAttivita fatta: checked e "Fatta il … da …"', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    var chiamata = false;
    await mostraNelKit(
      tester,
      RigaAttivita(
        titolo: 'Spesa',
        fatta: true,
        fattaIl: DateTime(2026, 11, 20),
        fattaDa: 'Danila',
        onFatta: () => chiamata = true,
      ),
    );
    expect(find.text('Fatta il 20 nov da Danila'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Segna come fatta: Spesa')),
      isSemantics(
        label: 'Segna come fatta: Spesa',
        isChecked: true,
        isEnabled: false,
      ),
    );
    await tester.tap(find.byKey(const Key('casella-attivita')));
    expect(chiamata, isFalse);
    semantica.dispose();
  });
}
