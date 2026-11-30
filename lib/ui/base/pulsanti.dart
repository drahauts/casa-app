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

/// Il pulsante principale del flusso di accesso, con gradiente del tema.
class PulsantePrimario extends StatelessWidget {
  const PulsantePrimario({
    super.key,
    required this.testo,
    required this.onPressed,
    this.occupato = false,
  }) : _icona = null;

  /// Azione degli stati vuoti: viola, icona 3D e altezza adattiva al testo.
  const PulsantePrimario.illustrato({
    super.key,
    required this.testo,
    required Widget this._icona,
    required VoidCallback this.onPressed,
  }) : occupato = false;

  final String testo;
  final VoidCallback? onPressed;
  final bool occupato;
  final Widget? _icona;

  @override
  Widget build(BuildContext context) {
    final colori = CasaColori.of(context);
    final raggio = BorderRadius.circular(
      _icona == null ? Raggi.medio : Raggi.extra,
    );
    final disabilitato = onPressed == null || occupato;
    final testoTema = _icona == null
        ? Theme.of(context).textTheme.labelLarge!
        : Theme.of(context).textTheme.titleLarge!
              .copyWith(fontWeight: FontWeight.w700);

    return Semantics(
      button: true,
      enabled: !disabilitato,
      label: testo,
      onTap: disabilitato ? null : onPressed,
      child: ExcludeSemantics(
        child: Opacity(
          opacity: disabilitato ? Misure.opacitaDisabilitato : 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: _icona == null
                  ? colori.sfumatura
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        colori.sfumatura.colors.first,
                        colori.primarioPieno,
                      ],
                    ),
              borderRadius: raggio,
              boxShadow: _icona == null
                  ? null
                  : [
                      BoxShadow(
                        color: colori.alonePiu.withValues(alpha: 0.22),
                        blurRadius: Spazi.xl,
                        offset: const Offset(0, Spazi.s),
                      ),
                    ],
            ),
            child: Material(
              color: _icona == null
                  ? CasaColori.veloPulsantePrimario
                  : Colors.transparent,
              borderRadius: raggio,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: disabilitato ? null : onPressed,
                borderRadius: raggio,
                child: IconTheme(
                  data: IconThemeData(color: colori.suPrimario),
                  child: DefaultTextStyle(
                    style: testoTema.copyWith(color: colori.suPrimario),
                    child: _icona == null
                        ? SizedBox(
                            height: Misure.altezzaPulsante,
                            child: Center(
                              child: EtichettaPulsante(
                                testo: testo,
                                occupato: occupato,
                              ),
                            ),
                          )
                        : ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: Misure.altezzaPulsante + Spazi.xs,
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: Spazi.xl,
                                vertical: Spazi.m,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _icona,
                                  const SizedBox(width: Spazi.m),
                                  Flexible(
                                    child: Text(
                                      testo,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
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
    this.colore,
  });

  final IconData icona;

  /// Il colore dell'icona; di base quello del testo.
  final Color? colore;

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
      color: colore ?? c.testo,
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
