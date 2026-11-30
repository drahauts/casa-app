import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('focus escluso da schermate nascoste e durante la transizione', (
    tester,
  ) async {
    final attivo = ValueNotifier(false);
    final focusOrigine = FocusNode();
    final focusDestinazione = FocusNode();
    addTearDown(attivo.dispose);
    addTearDown(focusOrigine.dispose);
    addTearDown(focusDestinazione.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: temaChiaro,
        home: ValueListenableBuilder(
          valueListenable: attivo,
          builder: (_, aperto, _) => TransizioneModulo(
            ingresso: const IngressoModulo(immagine: Immagini.portafoglio),
            attivo: aperto,
            origine: TextButton(
              focusNode: focusOrigine,
              onPressed: () {},
              child: const Text('Origine'),
            ),
            destinazione: TextButton(
              focusNode: focusDestinazione,
              onPressed: () {},
              child: const Text('Destinazione'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    focusOrigine.requestFocus();
    await tester.pump();
    expect(focusOrigine.hasFocus, isTrue);
    attivo.value = true;
    await tester.pump();
    expect(focusOrigine.hasFocus, isFalse);
    focusDestinazione.requestFocus();
    await tester.pump();
    expect(focusDestinazione.hasFocus, isFalse);
    await tester.pumpAndSettle();
    focusDestinazione.requestFocus();
    await tester.pump();
    expect(focusDestinazione.hasFocus, isTrue);
    focusOrigine.requestFocus();
    await tester.pump();
    expect(focusOrigine.hasFocus, isFalse);
    attivo.value = false;
    await tester.pump();
    expect(focusDestinazione.hasFocus, isFalse);
    await tester.pumpAndSettle();
    focusOrigine.requestFocus();
    await tester.pump();
    expect(focusOrigine.hasFocus, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'configurazione riutilizzabile, cache PNG e nessun rebuild per frame',
    (tester) async {
      final attivo = ValueNotifier(false);
      addTearDown(attivo.dispose);
      var buildOrigine = 0;
      var buildDestinazione = 0;
      final origine = Builder(
        builder: (_) {
          buildOrigine++;
          return const Text('Origine');
        },
      );
      final destinazione = Builder(
        builder: (_) {
          buildDestinazione++;
          return const Text('Destinazione');
        },
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: temaChiaro,
          home: ValueListenableBuilder(
            valueListenable: attivo,
            builder: (_, aperto, _) => TransizioneModulo(
              ingresso: const IngressoModulo(
                immagine: Immagini.archivio,
                durata: Duration(milliseconds: 600),
                durataRitorno: Duration(milliseconds: 100),
                curva: Curves.linear,
                curvaIcona: Curves.linear,
                dimensioneIcona: 120,
              ),
              attivo: aperto,
              origine: origine,
              destinazione: destinazione,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(TransizioneModulo));
      final pixel = (120 * MediaQuery.devicePixelRatioOf(context)).ceil();
      final provider = ResizeImage.resizeIfNeeded(
        pixel,
        null,
        const AssetImage(Immagini.archivio),
      );
      final cache = await provider.obtainCacheStatus(
        configuration: createLocalImageConfiguration(context),
      );
      // Il precaricamento può essere ancora pendente: non deve bloccare Home.
      expect(cache?.tracked, isTrue);
      attivo.value = true;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final icona = find.byKey(const Key('icona-ingresso-modulo'));
      expect(icona, findsOneWidget);
      final immagine = tester.widget<ImmagineIcona>(
        find.descendant(of: icona, matching: find.byType(ImmagineIcona)),
      );
      expect(immagine.percorso, Immagini.archivio);
      expect(immagine.dimensione, 120);
      final fade = tester.widget<FadeTransition>(
        find.byKey(const Key('modulo-destinazione')),
      );
      expect(fade.opacity.value, closeTo((0.5 - 0.15) / 0.85, 0.001));
      for (var frame = 0; frame < 20; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(icona, findsNothing);
      expect(buildOrigine, 1);
      expect(buildDestinazione, 1);
      attivo.value = false;
      await tester.pump();
      expect(icona, findsNothing);
      await tester.pump(const Duration(milliseconds: 101));
      expect(find.text('Origine'), findsOneWidget);
      expect(find.text('Destinazione'), findsNothing);
      expect(buildOrigine, 1);
      expect(buildDestinazione, 1);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'durate zero e destinazione inizialmente attiva sono supportate',
    (tester) async {
      final attivo = ValueNotifier(true);
      addTearDown(attivo.dispose);
      await tester.pumpWidget(
        MaterialApp(
          theme: temaScuro,
          home: ValueListenableBuilder(
            valueListenable: attivo,
            builder: (_, aperto, _) => TransizioneModulo(
              ingresso: const IngressoModulo(
                immagine: Immagini.portafoglio,
                durata: Duration.zero,
                durataRitorno: Duration.zero,
              ),
              attivo: aperto,
              origine: const Text('Origine'),
              destinazione: const Text('Destinazione'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Destinazione'), findsOneWidget);
      for (final valore in [false, true, false]) {
        attivo.value = valore;
        await tester.pump();
        expect(find.text(valore ? 'Destinazione' : 'Origine'), findsOneWidget);
        expect(find.byKey(const Key('icona-ingresso-modulo')), findsNothing);
      }
      expect(tester.takeException(), isNull);
    },
  );
}
