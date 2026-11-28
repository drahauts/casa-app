import 'package:casa/ui/catalogo/catalogo_page.dart';
import 'package:casa/ui/kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Il catalogo contiene un indicatore di caricamento che gira sempre:
// pumpAndSettle non finirebbe mai, quindi si avanza di un tempo fisso.
Future<void> avanza(WidgetTester tester) =>
    tester.pump(const Duration(milliseconds: 500));

void main() {
  setUpAll(preparaFormati);

  Future<void> mostra(
    WidgetTester tester, {
    Brightness luminosita = Brightness.dark,
    double scala = 1.0,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      CatalogoApp(luminositaIniziale: luminosita, scalaIniziale: scala),
    );
    await avanza(tester);
  }

  for (final luminosita in Brightness.values) {
    for (final scala in [1.0, 1.5]) {
      testWidgets('catalogo ${luminosita.name} a $scala× senza errori', (
        tester,
      ) async {
        await mostra(tester, luminosita: luminosita, scala: scala);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('il catalogo contiene tutti i componenti', (tester) async {
    await mostra(tester);
    const tipi = <Type>[
      SfondoCasa,
      SuperficieVetro,
      Saluto,
      CardTotale,
      RiquadroCategoria,
      GrigliaBento,
      IntestazioneSezione,
      RigaSpesa,
      RigaAttivita,
      BarraCasa,
      PulsantePiu,
      CampoImporto,
      SelettoreCategoria,
      AnteprimaAllegato,
      PulsanteAggiungiAllegato,
      CollegamentoSpesaAttivita,
      IntestazioneCasa,
      IndicatorePassi,
      RigaImpostazione,
      CardCodiceInvito,
      AvatarCasa,
      ChipCasa,
      StatoVuoto,
      Scheletro,
      BannerConnessione,
      FilledButton,
      OutlinedButton,
      TextButton,
      TextFormField,
      SegmentedButton<String>,
      TabBar,
      Switch,
      FilterChip,
      SearchBar,
      DropdownMenu<String>,
    ];
    for (final tipo in tipi) {
      expect(
        find.byType(tipo, skipOffstage: false),
        findsWidgets,
        reason: 'manca $tipo',
      );
    }
  });

  testWidgets('solo la barra usa la sfocatura', (tester) async {
    await mostra(tester);
    expect(find.byType(BackdropFilter, skipOffstage: false), findsOneWidget);
  });

  testWidgets('il selettore del tema cambia i colori', (tester) async {
    await mostra(tester);
    BuildContext dentro() =>
        tester.element(find.byType(CardTotale, skipOffstage: false).first);
    expect(identical(CasaColori.of(dentro()), CasaColori.scuro), isTrue);

    await tester.tap(find.text('Chiaro'));
    await avanza(tester);
    expect(identical(CasaColori.of(dentro()), CasaColori.chiaro), isTrue);
  });

  testWidgets('il selettore del testo ingrandisce a 1,5×', (tester) async {
    await mostra(tester);
    await tester.tap(find.text('1,5×'));
    await avanza(tester);
    final scala = MediaQuery.textScalerOf(
      tester.element(find.byType(CardTotale, skipOffstage: false).first),
    ).scale(10);
    expect(scala, 15);
    expect(tester.takeException(), isNull);
  });
}
