import 'package:casa/allegati/allegato.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('riconosce il PDF', () {
    final allegato = Allegato.fromJson({
      'id': 'f1',
      'path': 'h1/f1.pdf',
      'nome_file': 'fattura.pdf',
      'tipo_mime': 'application/pdf',
      'dimensione': 1024,
      'caricato_il': '2026-11-28T10:00:00Z',
    });
    expect(allegato.pdf, isTrue);
    expect(allegato.nomeFile, 'fattura.pdf');
  });
}
