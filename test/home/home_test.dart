import 'package:casa/home/home.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Home.fromJson legge i campi', () {
    final h = Home.fromJson({
      'id': 'h1',
      'nome': 'Casa Rossi',
      'codice_invito': 'ABCD2345',
      'creata_da': 'u1',
      'creata_il': '2026-11-27T10:00:00Z',
    });

    expect(h.id, 'h1');
    expect(h.nome, 'Casa Rossi');
    expect(h.codiceInvito, 'ABCD2345');
  });
}
