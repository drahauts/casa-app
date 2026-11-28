import 'dart:io';

import 'package:casa/ui/colori.dart';
import 'package:casa/ui/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _pesi = ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold'];

void main() {
  test('i file del font e la licenza OFL esistono', () {
    for (final peso in _pesi) {
      expect(
        File('assets/fonts/PlusJakartaSans-$peso.ttf').existsSync(),
        isTrue,
        reason: 'manca PlusJakartaSans-$peso.ttf',
      );
    }
    final licenza = File('assets/fonts/OFL.txt');
    expect(licenza.existsSync(), isTrue);
    expect(licenza.readAsStringSync(), contains('SIL Open Font License'));
  });

  test('il pubspec dichiara la famiglia PlusJakartaSans', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('family: PlusJakartaSans'));
    for (final peso in _pesi) {
      expect(pubspec, contains('assets/fonts/PlusJakartaSans-$peso.ttf'));
    }
  });

  for (final (nome, tema, colori, luminosita) in [
    ('temaScuro', temaScuro, CasaColori.scuro, Brightness.dark),
    ('temaChiaro', temaChiaro, CasaColori.chiaro, Brightness.light),
  ]) {
    test('$nome: brightness, ColorScheme ed estensione', () {
      expect(tema.brightness, luminosita);
      expect(tema.useMaterial3, isTrue);
      expect(tema.colorScheme.primary, colori.primario);
      expect(tema.colorScheme.surface, colori.sfondo);
      expect(tema.colorScheme.onSurface, colori.testo);
      expect(tema.colorScheme.error, colori.errore);
      expect(tema.scaffoldBackgroundColor, colori.sfondo);
      expect(identical(tema.extension<CasaColori>(), colori), isTrue);
    });

    test('$nome: totale 34/800 con cifre fisse, saluto 24/800', () {
      final totale = tema.textTheme.displaySmall!;
      expect(totale.fontSize, 34);
      expect(totale.fontWeight, FontWeight.w800);
      expect(totale.fontFeatures, contains(const FontFeature.tabularFigures()));
      expect(totale.fontFamily, 'PlusJakartaSans');
      final saluto = tema.textTheme.headlineSmall!;
      expect(saluto.fontSize, 24);
      expect(saluto.fontWeight, FontWeight.w800);
      expect(tema.textTheme.bodySmall!.color, colori.testoSecondario);
      expect(tema.textTheme.bodyLarge!.color, colori.testo);
    });

    test(
      '$nome: pulsante principale primarioPieno, alto 52, 40% da disabilitato',
      () {
        final stile = tema.filledButtonTheme.style!;
        expect(stile.backgroundColor!.resolve({}), colori.primarioPieno);
        expect(stile.foregroundColor!.resolve({}), colori.suPrimario);
        final disabilitato = stile.backgroundColor!.resolve({
          WidgetState.disabled,
        })!;
        expect(disabilitato.a, closeTo(0.4, 0.01));
        expect(stile.minimumSize!.resolve({})!.height, 52);
      },
    );

    test('$nome: campi riempiti in vetro, etichetta sempre sopra', () {
      final campi = tema.inputDecorationTheme;
      expect(campi.filled, isTrue);
      expect(campi.fillColor, colori.vetro);
      expect(campi.floatingLabelBehavior, FloatingLabelBehavior.always);
    });
  }
}
