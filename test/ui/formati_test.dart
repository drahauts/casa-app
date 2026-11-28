import 'package:casa/ui/formati.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(preparaFormati);

  group('importi', () {
    test('1.083,90 € con lo spazio non separabile', () {
      expect(formattaImporto(1083.9), '1.083,90 €');
    });

    test('stimato: ~84,00 €', () {
      expect(formattaImporto(84, stimato: true), '~84,00 €');
    });

    test('zero: 0,00 €', () {
      expect(formattaImporto(0), '0,00 €');
    });
  });

  group('date', () {
    final data = DateTime(2026, 11, 25);

    test('breve: 25 nov', () => expect(formattaDataBreve(data), '25 nov'));
    test(
      'lunga: 25 novembre 2026',
      () => expect(formattaDataLunga(data), '25 novembre 2026'),
    );
    test('mese: novembre', () => expect(formattaMese(data), 'novembre'));
  });

  group('leggiImporto', () {
    test('1.083,90 → 1083.9', () => expect(leggiImporto('1.083,90'), 1083.9));
    test('84 → 84', () => expect(leggiImporto('84'), 84));
    test('12,5 € → 12.5', () => expect(leggiImporto('12,5 €'), 12.5));
    test('vuoto → null', () => expect(leggiImporto(''), isNull));
    test('abc → null', () => expect(leggiImporto('abc'), isNull));

    // Tastiere con solo il punto decimale (Samsung, iPhone in inglese).
    test('12.50 → 12.5', () => expect(leggiImporto('12.50'), 12.5));
    test('84.5 → 84.5', () => expect(leggiImporto('84.5'), 84.5));
    test(
      '1.083 → 1083 (tre cifre: migliaia)',
      () => expect(leggiImporto('1.083'), 1083),
    );
    test(
      '1.083.000 → 1083000',
      () => expect(leggiImporto('1.083.000'), 1083000),
    );
  });

  test('plurale: 1 spesa, 4 spese, 0 spese', () {
    expect(plurale(1, 'spesa', 'spese'), '1 spesa');
    expect(plurale(4, 'spesa', 'spese'), '4 spese');
    expect(plurale(0, 'spesa', 'spese'), '0 spese');
  });

  test('formattaMeseAnno: "Novembre 2026"', () {
    expect(formattaMeseAnno(DateTime(2026, 11, 5)), 'Novembre 2026');
    expect(formattaMeseAnno(DateTime(2027, 1, 31)), 'Gennaio 2027');
  });
}
