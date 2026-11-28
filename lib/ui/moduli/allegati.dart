import 'package:flutter/material.dart';

import '../colori.dart';
import '../tokens.dart';

/// L'anteprima di un allegato (spec §8.7): 72×72, la miniatura di una foto
/// oppure l'icona del PDF con il nome del file.
class AnteprimaAllegato extends StatelessWidget {
  const AnteprimaAllegato({
    super.key,
    required this.nomeFile,
    this.miniatura,
    this.onTap,
  });

  final String nomeFile;

  /// La miniatura di una foto; null per un PDF.
  final ImageProvider? miniatura;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final angoli = BorderRadius.circular(Raggi.medio);
    final miniatura = this.miniatura;
    return Semantics(
      label: nomeFile,
      button: onTap != null,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: Misure.anteprimaAllegato,
        child: Material(
          type: MaterialType.transparency,
          child: Ink(
            decoration: BoxDecoration(
              color: c.vetro,
              borderRadius: angoli,
              border: Border.all(color: c.vetroBordo),
              image: miniatura == null
                  ? null
                  : DecorationImage(image: miniatura, fit: BoxFit.cover),
            ),
            child: InkWell(
              onTap: onTap,
              borderRadius: angoli,
              child: miniatura != null
                  ? const SizedBox.expand()
                  : Padding(
                      padding: const EdgeInsets.all(Spazi.xs),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.picture_as_pdf_rounded,
                            size: 28,
                            color: c.testoSecondario,
                          ),
                          const SizedBox(height: Spazi.xs / 2),
                          Text(
                            nomeFile,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall,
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

/// Il pulsante "+ Aggiungi allegato" (spec §8.7): stessa misura
/// dell'anteprima, bordo tratteggiato.
class PulsanteAggiungiAllegato extends StatelessWidget {
  const PulsanteAggiungiAllegato({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final angoli = BorderRadius.circular(Raggi.medio);
    return Semantics(
      label: 'Aggiungi allegato',
      button: true,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: Misure.anteprimaAllegato,
        child: CustomPaint(
          painter: _BordoTratteggiato(colore: c.testoSecondario),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onPressed,
              borderRadius: angoli,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_rounded, color: c.primario),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'Aggiungi',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Disegna un bordo arrotondato a trattini.
class _BordoTratteggiato extends CustomPainter {
  const _BordoTratteggiato({required this.colore});

  final Color colore;

  static const _trattino = 4.0;
  static const _vuoto = 4.0;

  @override
  void paint(Canvas canvas, Size size) {
    final pennello = Paint()
      ..color = colore
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final bordo = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          const Radius.circular(Raggi.medio),
        ),
      );
    for (final tratto in bordo.computeMetrics()) {
      var inizio = 0.0;
      while (inizio < tratto.length) {
        canvas.drawPath(
          tratto.extractPath(inizio, inizio + _trattino),
          pennello,
        );
        inizio += _trattino + _vuoto;
      }
    }
  }

  @override
  bool shouldRepaint(_BordoTratteggiato vecchio) => vecchio.colore != colore;
}
