import 'package:casa/core/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('validaEmail', () {
    test('vuota → messaggio', () {
      expect(validaEmail(''), "Inserisci un'email valida");
      expect(validaEmail(null), "Inserisci un'email valida");
    });

    test('senza @ → messaggio', () {
      expect(validaEmail('danila.example.com'), "Inserisci un'email valida");
    });

    test('senza punto dopo la @ → messaggio', () {
      expect(validaEmail('danila@example'), "Inserisci un'email valida");
    });

    test('valida (anche con spazi ai bordi) → null', () {
      expect(validaEmail(' danila@example.com '), isNull);
    });
  });

  group('validaPassword', () {
    test('7 caratteri → messaggio', () {
      expect(
        validaPassword('1234567'),
        'La password deve avere almeno 8 caratteri',
      );
      expect(validaPassword(null), 'La password deve avere almeno 8 caratteri');
    });

    test('8 caratteri → null', () {
      expect(validaPassword('12345678'), isNull);
    });
  });

  group('validaNome', () {
    test('vuoto o solo spazi → messaggio', () {
      expect(validaNome('   '), 'Inserisci il tuo nome');
      expect(validaNome(null), 'Inserisci il tuo nome');
    });

    test('più di 50 caratteri → messaggio', () {
      expect(validaNome('x' * 51), 'Massimo 50 caratteri');
    });

    test('valido → null', () {
      expect(validaNome('  Danila '), isNull);
      expect(validaNome('x' * 50), isNull);
    });
  });

  group('validaNomeCasa', () {
    test('vuoto → messaggio', () {
      expect(validaNomeCasa(' '), 'Inserisci il nome della casa');
    });

    test('più di 50 caratteri → messaggio', () {
      expect(validaNomeCasa('x' * 51), 'Massimo 50 caratteri');
    });

    test('valido → null', () {
      expect(validaNomeCasa('Casa Rossi'), isNull);
    });
  });

  group('codice', () {
    test('normalizzaCodice toglie gli spazi e mette in maiuscolo', () {
      expect(normalizzaCodice(' abcd2345 '), 'ABCD2345');
    });

    test('codice valido (anche minuscolo) → null', () {
      expect(validaCodice('abcd2345'), isNull);
    });

    test('lo 0 non è ammesso → Codice non valido', () {
      expect(validaCodice('ABCD0345'), 'Codice non valido');
    });

    test('lunghezza sbagliata → Codice non valido', () {
      expect(validaCodice('ABCD234'), 'Codice non valido');
      expect(validaCodice(null), 'Codice non valido');
    });
  });

  group('validaTitolo', () {
    test('vuoto o solo spazi → messaggio', () {
      expect(validaTitolo('   '), 'Inserisci il titolo');
      expect(validaTitolo(null), 'Inserisci il titolo');
    });

    test('81 caratteri → troppo lungo', () {
      expect(validaTitolo('a' * 81), 'Massimo 80 caratteri');
    });

    test('80 caratteri con spazi ai bordi → ok', () {
      expect(validaTitolo('  ${'a' * 80} '), isNull);
    });
  });

  group('validaImporto', () {
    for (final sbagliato in ['', '0', 'abc', '12,345', '100000000', '0,00']) {
      test('"$sbagliato" → messaggio', () {
        expect(validaImporto(sbagliato), 'Inserisci un importo valido');
      });
    }

    for (final giusto in ['1.083,90', '84.5', '12', '99.999.999,99']) {
      test('"$giusto" → ok', () {
        expect(validaImporto(giusto), isNull);
      });
    }
  });

  group('validaNote', () {
    test('null o vuote → ok', () {
      expect(validaNote(null), isNull);
      expect(validaNote(''), isNull);
    });

    test('501 caratteri → troppo lunghe', () {
      expect(validaNote('n' * 501), 'Massimo 500 caratteri');
    });
  });

  group('validator delle attività', () {
    test('titolo vuoto o troppo lungo', () {
      expect(validaTitoloAttivita('  '), 'Inserisci il titolo dell\'attività');
      expect(validaTitoloAttivita('x' * 51), 'Massimo 50 caratteri');
      expect(validaTitoloAttivita('x' * 50), isNull);
      expect(validaTitoloAttivita('  Rubinetto  '), isNull);
    });

    test('descrizione oltre il limite', () {
      expect(validaDescrizione('x' * 101), 'Massimo 100 caratteri');
      expect(validaDescrizione('x' * 100), isNull);
    });
  });
}
