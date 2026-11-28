import 'package:casa/core/app_exception.dart';
import 'package:casa/core/supabase_errors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

Future<String> messaggioDi(Object errore) async {
  try {
    await traduciErrori<void>(() async => throw errore);
  } on AppException catch (e) {
    return e.messaggio;
  }
  fail('traduciErrori doveva lanciare un AppException');
}

void main() {
  test('restituisce il valore se non ci sono errori', () async {
    expect(await traduciErrori(() async => 42), 42);
  });

  test('AuthException usa il codice', () async {
    expect(
      await messaggioDi(
        const AuthApiException('x', code: 'invalid_credentials'),
      ),
      'Email o password non corretti',
    );
  });

  test('AuthRetryableFetchException → Nessuna connessione', () async {
    expect(
      await messaggioDi(AuthRetryableFetchException()),
      'Nessuna connessione',
    );
  });

  test('errore delle RPC (P0001) usa il messaggio', () async {
    expect(
      await messaggioDi(
        const PostgrestException(message: 'CODICE_NON_VALIDO', code: 'P0001'),
      ),
      'Codice non valido',
    );
  });

  test('altro errore del database → generico', () async {
    expect(
      await messaggioDi(const PostgrestException(message: 'x', code: '42501')),
      'Qualcosa è andato storto, riprova',
    );
  });

  test('StorageException → generico', () async {
    expect(
      await messaggioDi(const StorageException('x')),
      'Qualcosa è andato storto, riprova',
    );
  });

  test('StorageException 413 → limite dimensione', () async {
    expect(
      await messaggioDi(const StorageException('x', statusCode: '413')),
      'Il file è troppo grande (massimo 10 MB)',
    );
  });

  test('ClientException (rete) → Nessuna connessione', () async {
    expect(
      await messaggioDi(ClientException('offline')),
      'Nessuna connessione',
    );
  });

  test("AppException passa così com'è", () async {
    expect(await messaggioDi(const AppException('Ciao')), 'Ciao');
  });
}
