import 'package:flutter/material.dart';

import '../base/superficie_vetro.dart';
import '../colori.dart';
import '../immagini.dart';
import '../tokens.dart';

/// La card "+" del carosello delle categorie: stessa forma dei riquadri,
/// in vetro con il bordo tratteggiato viola (come una zona in cui "lasciare"
/// qualcosa) e l'icona 3D del "+". Apre una nuova spesa e occupa il primo
/// posto libero di una pagina che non è piena.
class RiquadroAggiungi extends StatelessWidget {
  const RiquadroAggiungi({
    super.key,
    required this.onTap,
    this.etichetta = 'Aggiungi spesa',
    this.aspetto = Misure.aspettoRiquadro,
  });

  final VoidCallback onTap;
  final String etichetta;

  /// Larghezza / altezza della card, come quella dei riquadri accanto.
  final double aspetto;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    return AspectRatio(
      aspectRatio: aspetto,
      child: Semantics(
        button: true,
        label: etichetta,
        excludeSemantics: true,
        child: CustomPaint(
          foregroundPainter: _BordoTratteggiato(colore: c.primario),
          child: SuperficieVetro(
            raggio: Raggi.grande,
            padding: const EdgeInsets.all(Misure.paddingRiquadro),
            // Il bordo lo disegna [_BordoTratteggiato].
            bordo: Colors.transparent,
            onTap: onTap,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Image.asset(
                      Immagini.aggiungi,
                      width: Misure.iconaAggiungi,
                      height: Misure.iconaAggiungi,
                      cacheWidth:
                          (Misure.iconaAggiungi *
                                  MediaQuery.devicePixelRatioOf(context))
                              .ceil(),
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(height: Spazi.s),
                    Text(
                      etichetta,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Il contorno arrotondato della card, a trattini.
class _BordoTratteggiato extends CustomPainter {
  _BordoTratteggiato({required this.colore});

  final Color colore;

  @override
  void paint(Canvas canvas, Size size) {
    const meta = Misure.spessoreTratteggio / 2;
    final contorno = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(meta),
          const Radius.circular(Raggi.grande - meta),
        ),
      );
    final pennello = Paint()
      ..color = colore
      ..style = PaintingStyle.stroke
      ..strokeWidth = Misure.spessoreTratteggio
      ..strokeCap = StrokeCap.round;
    for (final tratto in contorno.computeMetrics()) {
      for (
        var inizio = 0.0;
        inizio < tratto.length;
        inizio += Misure.trattino + Misure.spazioTrattino
      ) {
        canvas.drawPath(
          tratto.extractPath(inizio, inizio + Misure.trattino),
          pennello,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_BordoTratteggiato oldDelegate) =>
      oldDelegate.colore != colore;
}
