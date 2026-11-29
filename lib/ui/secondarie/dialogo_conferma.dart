import 'package:flutter/material.dart';

import '../base/pulsanti.dart';
import '../tokens.dart';

/// Chiede conferma prima di un'azione (spec §8.7): annullare il "pagata",
/// eliminare, uscire dalla casa. Restituisce true solo se si sceglie [azione].
///
/// [illustrazione] è il percorso di un'illustrazione 3D mostrata in alto
/// (per esempio il cestino quando si elimina).
Future<bool> mostraDialogoConferma(
  BuildContext context, {
  required String titolo,
  required String frase,
  required String azione,
  bool distruttiva = false,
  String? illustrazione,
}) async {
  final risposta = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: illustrazione == null
          ? null
          : Image.asset(
              illustrazione,
              height: Misure.illustrazioneDialogo,
              cacheHeight:
                  (Misure.illustrazioneDialogo *
                          MediaQuery.devicePixelRatioOf(context))
                      .ceil(),
              excludeFromSemantics: true,
            ),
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
