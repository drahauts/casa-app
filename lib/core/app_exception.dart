/// Un errore da mostrare all'utente, con un messaggio già in italiano.
///
/// I repository traducono gli errori di Supabase (auth, database, storage,
/// rete) in un [AppException], così le schermate mostrano sempre
/// [messaggio] senza sapere da dove arriva l'errore.
class AppException implements Exception {
  const AppException(this.messaggio);

  final String messaggio;

  static const nessunaConnessione = AppException('Nessuna connessione');
  static const generico = AppException('Qualcosa è andato storto, riprova');
  static const giaInUnaCasa = AppException('Fai già parte di una casa');
  static const spesaNonTrovata = AppException('Spesa non trovata');
  static const attivitaNonAccessibile = AppException(
    'Attività non più accessibile',
  );
  static const fileVuoto = AppException('Il file è vuoto');
  static const fileTroppoGrande = AppException(
    'Il file è troppo grande (massimo 10 MB)',
  );
  static const formatoNonSupportato = AppException(
    'Formato non supportato: scegli una foto o un PDF',
  );

  /// Traduce il codice di errore di Supabase Auth (`AuthException.code`).
  factory AppException.fromAuthCode(String? code) {
    switch (code) {
      case 'invalid_credentials':
        return const AppException('Email o password non corretti');
      case 'user_already_exists':
      case 'email_exists':
        return const AppException('Esiste già un account con questa email');
      case 'weak_password':
        return const AppException('La password deve avere almeno 8 caratteri');
      default:
        return generico;
    }
  }

  /// Traduce il messaggio fisso lanciato dalle nostre RPC (casa e spese).
  factory AppException.fromRpcMessage(String message) {
    switch (message) {
      case 'CODICE_NON_VALIDO':
        return const AppException('Codice non valido');
      case 'HAI_GIA_UNA_CASA':
        return giaInUnaCasa;
      case 'NOME_CASA_NON_VALIDO':
        return const AppException('Inserisci il nome della casa');
      case 'SPESA_NON_TROVATA':
        return spesaNonTrovata;
      case 'ATTIVITA_NON_ACCESSIBILE':
        return attivitaNonAccessibile;
      case 'ASSEGNATARIO_NON_DISPONIBILE':
        return const AppException(
          'Il membro selezionato non fa più parte della casa',
        );
      case 'ATTIVITA_CON_SPESE':
        return const AppException(
          'Scollega le spese prima di rendere privata questa attività',
        );
      default:
        return generico;
    }
  }

  @override
  String toString() => messaggio;
}
