import 'dart:typed_data';

import 'package:casa/allegati/allegati_controller.dart';
import 'package:casa/allegati/allegato.dart';
import 'package:casa/allegati/file_scelto.dart';
import 'package:casa/allegati/sezione_allegati.dart';
import 'package:casa/core/app_exception.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes.dart';
import '../ui/aiuto.dart';

Allegato pdfSalvato(String id) => Allegato(
  id: id,
  path: 'h/$id.pdf',
  nomeFile: '$id.pdf',
  tipoMime: 'application/pdf',
  dimensione: 10,
  caricatoIl: DateTime(2026),
);

void main() {
  late FakeAllegatiRepository repo;
  late AllegatiController controller;
  late FakeSceglitoreFile sceglitore;
  late List<Uri> aperti;
  var apriRiesce = true;

  setUp(() async {
    repo = FakeAllegatiRepository()..lista.add(pdfSalvato('fattura'));
    controller = AllegatiController(
      repository: repo,
      tipo: TipoProprietario.attivita,
      proprietarioId: 't1',
    );
    await controller.carica();
    sceglitore = FakeSceglitoreFile(
      file: FileScelto.daFile(
        byte: Uint8List.fromList([1, 2]),
        nome: 'ricevuta.pdf',
      ),
    );
    aperti = [];
    apriRiesce = true;
  });

  Future<void> monta(WidgetTester tester, {double scala = 1}) => mostraNelKit(
    tester,
    ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SezioneAllegati(
          controller: controller,
          sceglitore: sceglitore,
          apriUrl: (url) async {
            aperti.add(url);
            return apriRiesce;
          },
        ),
      ],
    ),
    scala: scala,
  );

  testWidgets('mostra gli allegati e il pulsante per aggiungerne', (
    tester,
  ) async {
    await monta(tester);
    expect(find.bySemanticsLabel('fattura.pdf'), findsOneWidget);
    expect(find.bySemanticsLabel('Aggiungi allegato'), findsOneWidget);
  });

  testWidgets('Aggiungi → Scegli un PDF carica il file', (tester) async {
    await monta(tester);
    await tester.tap(find.bySemanticsLabel('Aggiungi allegato'));
    await tester.pumpAndSettle();
    expect(find.text('Scatta una foto'), findsOneWidget);
    expect(find.text('Scegli dalla galleria'), findsOneWidget);
    await tester.tap(find.text('Scegli un PDF'));
    await tester.pumpAndSettle();
    expect(repo.chiamateCarica, 1);
    expect(find.bySemanticsLabel('ricevuta.pdf'), findsOneWidget);
  });

  testWidgets('un file troppo grande dà il messaggio e non carica', (
    tester,
  ) async {
    sceglitore.errore = AppException.fileTroppoGrande;
    await monta(tester);
    await tester.tap(find.bySemanticsLabel('Aggiungi allegato'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scegli un PDF'));
    await tester.pumpAndSettle();
    expect(
      find.text('Il file è troppo grande (massimo 10 MB)'),
      findsOneWidget,
    );
    expect(repo.chiamateCarica, 0);
  });

  testWidgets('un errore della fotocamera non rompe la pagina', (tester) async {
    sceglitore.errore = PlatformException(code: 'camera_access_denied');
    await monta(tester);
    await tester.tap(find.bySemanticsLabel('Aggiungi allegato'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scatta una foto'));
    await tester.pumpAndSettle();
    expect(find.text('Qualcosa è andato storto, riprova'), findsOneWidget);
  });

  testWidgets('Apri su un PDF apre l\'URL firmato', (tester) async {
    await monta(tester);
    await tester.tap(find.bySemanticsLabel('fattura.pdf'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apri'));
    await tester.pumpAndSettle();
    expect(aperti.single.toString(), 'https://foto.test/h/fattura.pdf');
  });

  testWidgets('se il PDF non si apre lo dice', (tester) async {
    apriRiesce = false;
    await monta(tester);
    await tester.tap(find.bySemanticsLabel('fattura.pdf'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apri'));
    await tester.pumpAndSettle();
    expect(find.text('Impossibile aprire il file'), findsOneWidget);
  });

  testWidgets('Elimina chiede conferma ed elimina', (tester) async {
    await monta(tester);
    await tester.tap(find.bySemanticsLabel('fattura.pdf'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Elimina'));
    await tester.pumpAndSettle();
    expect(find.text("Eliminare l'allegato?"), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Elimina'));
    await tester.pumpAndSettle();
    expect(repo.chiamateElimina, 1);
    expect(find.text('Allegato eliminato'), findsOneWidget);
  });

  testWidgets('6 allegati con il testo a 1,5× non vanno in overflow', (
    tester,
  ) async {
    for (var i = 0; i < 5; i++) {
      repo.lista.add(pdfSalvato('documento-con-nome-lungo-$i'));
    }
    await controller.carica();
    await monta(tester, scala: 1.5);
    expect(tester.takeException(), isNull);
  });
}
