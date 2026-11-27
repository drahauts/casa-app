import 'package:casa/app.dart';
import 'package:casa/ui/colori.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  BuildContext contesto(WidgetTester tester) =>
      tester.element(find.text('Supabase non configurato'));

  testWidgets('CasaApp segue il telefono', (tester) async {
    await tester.pumpWidget(const CasaApp(supabaseConfigured: false));

    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.system);
  });

  testWidgets('telefono scuro → tema scuro', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const CasaApp(supabaseConfigured: false));

    final colori = Theme.of(contesto(tester)).extension<CasaColori>();
    expect(identical(colori, CasaColori.scuro), isTrue);
  });

  testWidgets('telefono chiaro → tema chiaro', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await tester.pumpWidget(const CasaApp(supabaseConfigured: false));

    final colori = Theme.of(contesto(tester)).extension<CasaColori>();
    expect(identical(colori, CasaColori.chiaro), isTrue);
  });

  testWidgets('l\'app è in italiano', (tester) async {
    await tester.pumpWidget(const CasaApp(supabaseConfigured: false));

    final context = contesto(tester);
    expect(Localizations.localeOf(context), const Locale('it', 'IT'));
    expect(MaterialLocalizations.of(context).cancelButtonLabel, 'Annulla');
  });
}
