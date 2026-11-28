import 'package:casa/attivita/attivita.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('legge date locali e stato da una riga', () {
    final aperta = Attivita.fromJson({
      'id': 'a1',
      'titolo': 'Riparare il rubinetto',
      'descrizione': null,
      'scadenza': '2026-12-01',
      'fatta_il': null,
      'fatta_da': null,
      'creata_il': '2026-11-28T10:00:00Z',
    });
    expect(aperta.scadenza, DateTime(2026, 12, 1));
    expect(aperta.fatta, isFalse);

    final fatta = Attivita.fromJson({
      'id': 'a2',
      'titolo': 'Cambiare lampadina',
      'descrizione': 'Ingresso',
      'scadenza': null,
      'fatta_il': '2026-11-28T11:00:00Z',
      'fatta_da': 'u1',
      'creata_il': '2026-11-28T10:00:00Z',
    });
    expect(fatta.fatta, isTrue);
    expect(fatta.fattaDa, 'u1');
  });
}
