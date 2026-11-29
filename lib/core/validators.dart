/// Controlli sui campi dei moduli. Ogni funzione restituisce il messaggio
/// d'errore da mostrare, oppure null se il valore va bene (è il formato che
/// si aspetta `TextFormField.validator`).
library;

import 'package:flutter/widgets.dart' show StringCharacters;

import '../ui/formati.dart' show leggiImporto;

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

const lunghezzaMassimaTitolo = 80;
const lunghezzaMassimaNote = 500;

/// Il più grande importo che il database accetta.
const importoMassimo = 99999999.99;

String? validaTitolo(String? v) {
  final testo = (v ?? '').trim();
  if (testo.isEmpty) return 'Inserisci il titolo';
  if (testo.length > lunghezzaMassimaTitolo) return 'Massimo 80 caratteri';
  return null;
}

/// Maggiore di 0, al massimo 2 decimali e non oltre [importoMassimo].
String? validaImporto(String? v) {
  const messaggio = 'Inserisci un importo valido';
  final importo = leggiImporto(v ?? '');
  if (importo == null || importo <= 0 || importo > importoMassimo) {
    return messaggio;
  }
  // 12,345 ha 3 decimali: il database lo rifiuterebbe.
  final centesimi = importo * 100;
  if ((centesimi - centesimi.round()).abs() > 1e-6) return messaggio;
  return null;
}

String? validaNote(String? v) {
  if ((v ?? '').trim().length > lunghezzaMassimaNote) {
    return 'Massimo 500 caratteri';
  }
  return null;
}

const lunghezzaMassimaTitoloAttivita = 50;
const lunghezzaMassimaDescrizioneAttivita = 100;

String? validaTitoloAttivita(String? v) {
  final testo = (v ?? '').trim();
  if (testo.isEmpty) return 'Inserisci il titolo dell\'attività';
  if (testo.characters.length > lunghezzaMassimaTitoloAttivita) {
    return 'Massimo $lunghezzaMassimaTitoloAttivita caratteri';
  }
  return null;
}

String? validaDescrizione(String? v) {
  if ((v ?? '').trim().characters.length >
      lunghezzaMassimaDescrizioneAttivita) {
    return 'Massimo $lunghezzaMassimaDescrizioneAttivita caratteri';
  }
  return null;
}
