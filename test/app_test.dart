import 'package:casa/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CasaApp mostra il titolo Casa', (tester) async {
    await tester.pumpWidget(const CasaApp(supabaseConfigured: false));

    expect(find.text('Casa'), findsOneWidget);
  });

  testWidgets('senza configurazione mostra lo stato e non va in crash',
      (tester) async {
    await tester.pumpWidget(const CasaApp(supabaseConfigured: false));

    expect(find.text('Supabase non configurato'), findsOneWidget);
  });

  testWidgets('con configurazione mostra Supabase configurato',
      (tester) async {
    await tester.pumpWidget(const CasaApp(supabaseConfigured: true));

    expect(find.text('Supabase configurato ✅'), findsOneWidget);
  });
}
