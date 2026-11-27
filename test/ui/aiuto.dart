import 'package:casa/ui/tema.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// Monta [figlio] con il tema del kit, in italiano, con il testo a [scala].
Future<void> mostraNelKit(
  WidgetTester tester,
  Widget figlio, {
  Brightness luminosita = Brightness.dark,
  double scala = 1.0,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: luminosita == Brightness.dark ? temaScuro : temaChiaro,
      locale: const Locale('it', 'IT'),
      supportedLocales: const [Locale('it', 'IT')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scala)),
        child: child!,
      ),
      home: Scaffold(body: figlio),
    ),
  );
}
