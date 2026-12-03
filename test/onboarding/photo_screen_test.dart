import 'dart:typed_data';

import 'package:casa/onboarding/onboarding_controller.dart';
import 'package:casa/onboarding/photo_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

import '../fakes.dart';

void main() {
  late FakeProfileRepository profiles;
  late OnboardingController controller;
  final byte = Uint8List.fromList([1, 2, 3, 4]);

  setUp(() async {
    profiles = FakeProfileRepository();
    controller = OnboardingController(
      auth: FakeAuthRepository(userId: 'u1'),
      profiles: profiles,
      homes: FakeHomeRepository(),
      sessione: sessioneDiProva(),
    );
    await controller.avvia();
    controller.impostaNome('Danila');
  });

  Future<void> mostra(WidgetTester tester, {XFile? foto}) => tester.pumpWidget(
    MaterialApp(
      home: PhotoScreen(controller: controller, scegliFoto: () async => foto),
    ),
  );

  testWidgets('"Salta" salva il profilo senza foto', (tester) async {
    await mostra(tester);

    await tester.tap(find.text('Salta'));
    await tester.pumpAndSettle();

    expect(profiles.saveMineChiamate, 1);
    expect(profiles.ultimoNome, 'Danila');
    expect(profiles.ultimaFoto, isNull);
  });

  testWidgets('senza foto scelta "Continua" non c\'è', (tester) async {
    await mostra(tester);

    expect(find.text('Continua'), findsNothing);
  });

  testWidgets(
    'scelta una foto, l\'anteprima è visibile e "Continua" passa i byte',
    (tester) async {
      // Come ImagePicker: sul mobile il nome si ricava dal percorso del file.
      await mostra(
        tester,
        foto: XFile.fromData(byte, name: 'foto.PNG', path: 'cache/foto.PNG'),
      );

      await tester.tap(find.text('Scegli una foto'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('anteprima-foto')), findsOneWidget);

      await tester.tap(find.text('Continua'));
      await tester.pumpAndSettle();

      expect(profiles.saveMineChiamate, 1);
      expect(profiles.ultimaFoto, byte);
      expect(profiles.ultimaEstensione, 'png');
    },
  );

  testWidgets('se la scelta viene annullata non cambia niente', (tester) async {
    await mostra(tester);

    await tester.tap(find.text('Scegli una foto'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('anteprima-foto')), findsNothing);
    expect(profiles.saveMineChiamate, 0);
  });
}
