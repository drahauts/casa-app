import 'dart:typed_data';

import 'package:casa/allegati/file_scelto.dart';
import 'package:casa/core/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rileva pdf e normalizza jpeg', () {
    final pdf = FileScelto.daFile(
      byte: Uint8List.fromList([1]),
      nome: 'Fattura.PDF',
    );
    expect(pdf.tipoMime, 'application/pdf');
    expect(pdf.estensione, 'pdf');
    final jpeg = FileScelto.daFile(
      byte: Uint8List.fromList([1]),
      nome: 'foto.jpeg',
    );
    expect(jpeg.tipoMime, 'image/jpeg');
    expect(jpeg.estensione, 'jpg');
  });

  test('rifiuta estensioni non consentite e file oltre 10 MB', () {
    expect(
      () => FileScelto.daFile(byte: Uint8List(1), nome: 'foto.heic'),
      throwsA(same(AppException.formatoNonSupportato)),
    );
    expect(
      () => FileScelto.daFile(
        byte: Uint8List(dimensioneMassimaAllegato + 1),
        nome: 'grande.pdf',
      ),
      throwsA(same(AppException.fileTroppoGrande)),
    );
  });

  test('limita il nome mantenendo estensione', () {
    final file = FileScelto.daFile(
      byte: Uint8List.fromList([1]),
      nome: '${'a' * 196}.pdf',
    );
    expect(file.nome.length, 120);
    expect(file.nome, endsWith('.pdf'));
  });

  test('un file vuoto viene rifiutato', () {
    expect(
      () => FileScelto.daFile(byte: Uint8List(0), nome: 'vuoto.pdf'),
      throwsA(same(AppException.fileVuoto)),
    );
  });

  test('accorciando il nome non spezza le emoji', () {
    final nome = '${'a' * 114}😀😀.pdf';
    final f = FileScelto.daFile(byte: Uint8List.fromList([1]), nome: nome);
    expect(f.nome.endsWith('.pdf'), isTrue);
    // Nessuna metà di emoji (surrogato) rimasta da sola.
    expect(f.nome.runes.every((r) => r < 0xD800 || r > 0xDFFF), isTrue);
  });
}
