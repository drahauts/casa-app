import 'package:casa/core/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppException.fromAuthCode', () {
    test('invalid_credentials → credenziali sbagliate', () {
      expect(
        AppException.fromAuthCode('invalid_credentials').messaggio,
        'Email o password non corretti',
      );
    });

    test('user_already_exists → email già registrata', () {
      expect(
        AppException.fromAuthCode('user_already_exists').messaggio,
        'Esiste già un account con questa email',
      );
    });

    test('email_exists → email già registrata', () {
      expect(
        AppException.fromAuthCode('email_exists').messaggio,
        'Esiste già un account con questa email',
      );
    });

    test('weak_password → password corta', () {
      expect(
        AppException.fromAuthCode('weak_password').messaggio,
        'La password deve avere almeno 8 caratteri',
      );
    });

    test('codice sconosciuto → messaggio generico', () {
      expect(
        AppException.fromAuthCode('over_request_rate_limit').messaggio,
        'Qualcosa è andato storto, riprova',
      );
    });

    test('codice null → messaggio generico', () {
      expect(
        AppException.fromAuthCode(null).messaggio,
        'Qualcosa è andato storto, riprova',
      );
    });
  });

  group('AppException.fromRpcMessage', () {
    test('CODICE_NON_VALIDO → Codice non valido', () {
      expect(
        AppException.fromRpcMessage('CODICE_NON_VALIDO').messaggio,
        'Codice non valido',
      );
    });

    test('HAI_GIA_UNA_CASA → Fai già parte di una casa', () {
      expect(
        AppException.fromRpcMessage('HAI_GIA_UNA_CASA').messaggio,
        'Fai già parte di una casa',
      );
    });

    test('NOME_CASA_NON_VALIDO → Inserisci il nome della casa', () {
      expect(
        AppException.fromRpcMessage('NOME_CASA_NON_VALIDO').messaggio,
        'Inserisci il nome della casa',
      );
    });

    test('messaggio sconosciuto → messaggio generico', () {
      expect(
        AppException.fromRpcMessage('NON_AUTENTICATO').messaggio,
        'Qualcosa è andato storto, riprova',
      );
    });
  });

  test('nessunaConnessione ha il messaggio giusto', () {
    expect(AppException.nessunaConnessione.messaggio, 'Nessuna connessione');
  });

  test('toString restituisce il messaggio', () {
    expect(const AppException('Ciao').toString(), 'Ciao');
  });

  test('SPESA_NON_TROVATA → "Spesa non trovata"', () {
    expect(
      AppException.fromRpcMessage('SPESA_NON_TROVATA').messaggio,
      'Spesa non trovata',
    );
    expect(AppException.spesaNonTrovata.messaggio, 'Spesa non trovata');
  });
}
