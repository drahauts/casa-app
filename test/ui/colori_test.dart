import 'package:casa/core/categoria_spesa.dart';
import 'package:casa/ui/categorie.dart';
import 'package:casa/ui/colori.dart';
import 'package:casa/ui/tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('8 categorie in tutti e due i temi', () {
    expect(CasaColori.scuro.categorie.length, 8);
    expect(CasaColori.chiaro.categorie.length, 8);
  });

  test('icone delle categorie (spec §7.2)', () {
    expect(CategoriaSpesa.affitto.icona, Icons.home_rounded);
    expect(CategoriaSpesa.condominio.icona, Icons.apartment_rounded);
    expect(CategoriaSpesa.luce.icona, Icons.lightbulb_rounded);
    expect(CategoriaSpesa.gas.icona, Icons.local_fire_department_rounded);
    expect(CategoriaSpesa.acqua.icona, Icons.water_drop_rounded);
    expect(CategoriaSpesa.internet.icona, Icons.wifi_rounded);
    expect(CategoriaSpesa.manutenzione.icona, Icons.build_rounded);
    expect(CategoriaSpesa.altro.icona, Icons.category_rounded);
  });

  test('etichette delle categorie in italiano', () {
    expect(CategoriaSpesa.manutenzione.etichetta, 'Manutenzione');
  });

  test('lerp va da scuro a chiaro', () {
    expect(
      CasaColori.scuro.lerp(CasaColori.chiaro, 0).sfondo,
      CasaColori.scuro.sfondo,
    );
    expect(
      CasaColori.scuro.lerp(CasaColori.chiaro, 1).sfondo,
      CasaColori.chiaro.sfondo,
    );
  });

  test('copyWith cambia solo il campo dato', () {
    final c = CasaColori.scuro.copyWith(testo: const Color(0xFF123456));
    expect(c.testo, const Color(0xFF123456));
    expect(c.sfondo, CasaColori.scuro.sfondo);
  });

  Future<CasaColori> leggi(WidgetTester tester, ThemeData tema) async {
    late CasaColori letti;
    await tester.pumpWidget(
      MaterialApp(
        theme: tema,
        home: Builder(
          builder: (context) {
            letti = CasaColori.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    return letti;
  }

  testWidgets('senza estensione, of() usa il tema scuro se è scuro', (
    tester,
  ) async {
    final c = await leggi(tester, ThemeData(brightness: Brightness.dark));
    expect(identical(c, CasaColori.scuro), isTrue);
  });

  testWidgets('senza estensione, of() usa il tema chiaro se è chiaro', (
    tester,
  ) async {
    final c = await leggi(tester, ThemeData(brightness: Brightness.light));
    expect(identical(c, CasaColori.chiaro), isTrue);
  });

  testWidgets('con l\'estensione, of() la restituisce', (tester) async {
    final c = await leggi(
      tester,
      ThemeData(extensions: const [CasaColori.scuro]),
    );
    expect(identical(c, CasaColori.scuro), isTrue);
  });

  Future<Duration> durata(WidgetTester tester, {required bool ridotto}) async {
    late Duration d;
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(disableAnimations: ridotto),
        child: Builder(
          builder: (context) {
            d = Movimento.durata(context, Movimento.media);
            return const SizedBox();
          },
        ),
      ),
    );
    return d;
  }

  testWidgets('Movimento.durata: normale 250 ms', (tester) async {
    expect(await durata(tester, ridotto: false), Movimento.media);
    expect(Movimento.media, const Duration(milliseconds: 250));
    expect(Movimento.breve, const Duration(milliseconds: 150));
  });

  testWidgets('Movimento.durata: zero con "riduci movimento"', (tester) async {
    expect(await durata(tester, ridotto: true), Duration.zero);
  });
}
