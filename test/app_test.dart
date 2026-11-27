import 'package:casa/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CasaApp mostra il titolo Casa', (tester) async {
    await tester.pumpWidget(const CasaApp(supabaseConfigured: false));

    expect(find.text('Casa'), findsOneWidget);
  });
}
