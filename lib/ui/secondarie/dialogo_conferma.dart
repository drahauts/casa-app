import 'package:flutter/material.dart';

import '../base/pulsanti.dart';

/// Chiede conferma prima di un'azione (spec §8.7): annullare il "pagata",
/// eliminare, uscire dalla casa. Restituisce true solo se si sceglie [azione].
Future<bool> mostraDialogoConferma(
  BuildContext context, {
  required String titolo,
  required String frase,
  required String azione,
  bool distruttiva = false,
}) async {
  final risposta = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titolo),
      content: Text(frase),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Annulla'),
        ),
        FilledButton(
          style: distruttiva ? stileDistruttivo(context) : null,
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(azione),
        ),
      ],
    ),
  );
  return risposta ?? false;
}
