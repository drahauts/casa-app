import 'package:casa/attivita/attivita.dart';
import 'package:casa/attivita/carosello_attivita.dart';
import 'package:casa/attivita/post_it_attivita.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../ui/aiuto.dart';
import '../fakes.dart';

void main() {
  setUpAll(preparaFormati);
  List<Attivita> lista(int n, {bool lungo = false}) => [
    for (var i = 0; i < n; i++)
      Attivita(
        id: '$i',
        titolo: lungo
            ? 'Chiamare il tecnico della caldaia per la revisione annuale obbligatoria $i'
            : 'Cosa $i',
        scadenza: DateTime(2026, 12, 1),
        priorita: PrioritaAttivita.alta,
        creataIl: DateTime(2026, 11, 29),
      ),
  ];
  for (final n in [0, 1, 3, 4, 10, 20]) {
    testWidgets(
      '$n attività sono tutte raggiungibili, massimo tre per pagina',
      (tester) async {
        await mostraNelKit(
          tester,
          SingleChildScrollView(
            child: CaroselloAttivita(
              attivita: lista(n),
              oggi: DateTime(2026, 11, 29),
              onApri: (_) {},
              onCompleta: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        final pagine = (n / 3).ceil();
        if (n == 0) {
          expect(find.byType(PageView), findsNothing);
          return;
        }
        expect(
          find.byType(IndicatorePassi),
          n <= 3 ? findsNothing : findsOneWidget,
        );
        for (var pagina = 0; pagina < pagine; pagina++) {
          for (var i = pagina * 3; i < n && i < (pagina + 1) * 3; i++) {
            expect(find.text('Cosa $i'), findsOneWidget);
          }
          final visibili = find.byType(PostItAttivita).evaluate().where((e) {
            final box = e.renderObject as RenderBox;
            final centro = box.localToGlobal(box.size.center(Offset.zero));
            return centro.dx >= 0 &&
                centro.dx <= tester.view.physicalSize.width;
          });
          expect(visibili.length, lessThanOrEqualTo(3));
          if (pagina + 1 < pagine) {
            await tester.drag(find.byType(PageView), const Offset(-800, 0));
            await tester.pumpAndSettle();
          }
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
  for (final scala in [1.0, 1.5, 2.0]) {
    for (final luminosita in Brightness.values) {
      testWidgets('titoli lunghi, telefono e scala $scala, $luminosita', (
        tester,
      ) async {
        comeUnTelefono(tester);
        var aperte = 0;
        var completate = 0;
        await mostraNelKit(
          tester,
          SingleChildScrollView(
            child: CaroselloAttivita(
              attivita: lista(4, lungo: true),
              oggi: DateTime(2026, 11, 29),
              onApri: (_) => aperte++,
              onCompleta: (_) => completate++,
            ),
          ),
          scala: scala,
          luminosita: luminosita,
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.tap(find.byKey(const Key('casella-attivita')).first);
        await tester.pumpAndSettle();
        expect(completate, 1);
        expect(aperte, 0);
        await tester.drag(find.byType(PageView), const Offset(-400, 0));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
