import 'package:flutter/material.dart';

import '../colori.dart';
import '../tokens.dart';

/// Il contenuto di un pulsante: il testo, oppure un piccolo indicatore di
/// caricamento mentre la richiesta è in corso (spec §8.5).
class EtichettaPulsante extends StatelessWidget {
  const EtichettaPulsante({
    super.key,
    required this.testo,
    this.occupato = false,
  });

  final String testo;
  final bool occupato;

  @override
  Widget build(BuildContext context) {
    if (!occupato) return Text(testo);
    // Il colore è quello del testo del pulsante, che Flutter mette
    // nell'IconTheme del pulsante.
    return Semantics(
      label: testo,
      child: SizedBox.square(
        dimension: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: IconTheme.of(context).color,
        ),
      ),
    );
  }
}

/// Lo stile del pulsante distruttivo ("Esci dalla casa", "Elimina"):
/// come il principale, ma in `errore` (spec §8.5).
ButtonStyle stileDistruttivo(BuildContext context) {
  final c = CasaColori.of(context);
  return FilledButton.styleFrom(
    backgroundColor: c.errore,
    foregroundColor: c.suPrimario,
  );
}

/// Un cerchio di vetro da 40 px con un'icona, dentro un'area da 48
/// (Impostazioni, Indietro).
class PulsanteCerchio extends StatelessWidget {
  const PulsanteCerchio({
    super.key,
    required this.icona,
    required this.etichetta,
    required this.onPressed,
  });

  final IconData icona;

  /// Per il tooltip e lo screen reader: l'icona non ha testo accanto.
  final String etichetta;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    return IconButton(
      onPressed: onPressed,
      tooltip: etichetta,
      icon: Icon(icona),
      color: c.testo,
      style: IconButton.styleFrom(
        backgroundColor: c.vetro,
        side: BorderSide(color: c.vetroBordo),
        fixedSize: const Size.square(Misure.cerchio),
        minimumSize: const Size.square(Misure.cerchio),
        // L'area da toccare resta di 48 anche se il cerchio è da 40.
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
    );
  }
}
