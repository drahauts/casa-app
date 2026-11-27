/// Controlli sui campi dei moduli. Ogni funzione restituisce il messaggio
/// d'errore da mostrare, oppure null se il valore va bene (è il formato che
/// si aspetta `TextFormField.validator`).
library;

final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Alfabeto del codice d'invito: niente 0, O, 1, I (si confondono).
final _codice = RegExp(r'^[A-HJ-NP-Z2-9]{8}$');

const lunghezzaMinimaPassword = 8;
const lunghezzaMassimaNome = 50;

String? validaEmail(String? v) {
  final email = (v ?? '').trim();
  if (!_email.hasMatch(email)) return "Inserisci un'email valida";
  return null;
}

String? validaPassword(String? v) {
  if ((v ?? '').length < lunghezzaMinimaPassword) {
    return 'La password deve avere almeno 8 caratteri';
  }
  return null;
}

String? _validaTesto(String? v, String seVuoto) {
  final testo = (v ?? '').trim();
  if (testo.isEmpty) return seVuoto;
  if (testo.length > lunghezzaMassimaNome) return 'Massimo 50 caratteri';
  return null;
}

String? validaNome(String? v) => _validaTesto(v, 'Inserisci il tuo nome');

String? validaNomeCasa(String? v) =>
    _validaTesto(v, 'Inserisci il nome della casa');

String normalizzaCodice(String v) => v.trim().toUpperCase();

String? validaCodice(String? v) {
  if (!_codice.hasMatch(normalizzaCodice(v ?? ''))) return 'Codice non valido';
  return null;
}
