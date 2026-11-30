import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/scadenze.dart';
import '../ui/kit.dart';
import 'attivita.dart';

/// Un foglietto compatto. Palette e inchiostro derivano dai token di Casa.
class PostItAttivita extends StatelessWidget {
  const PostItAttivita({
    super.key,
    required this.attivita,
    required this.oggi,
    required this.indice,
    required this.onApri,
    this.onCompleta,
  });
  final Attivita attivita;
  final DateTime oggi;
  final int indice;
  final VoidCallback onApri;
  final VoidCallback? onCompleta;

  static const _altezzaMinima = Misure.areaMinima * 2;
  static const _distanzaTitoloScadenza = Spazi.s;
  static const _paddingContenuto = EdgeInsets.only(
    left: Spazi.m,
    right: Spazi.m,
    top: Spazi.xl + Spazi.xs,
    bottom: Spazi.l,
  );

  static TextStyle titoloStyle(BuildContext context) => Theme.of(context)
      .textTheme
      .titleLarge!
      .copyWith(
        color: CasaColori.chiaro.testo,
        height: 1.25,
        fontWeight: FontWeight.w700,
      );
  static TextStyle dettaglioStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodyMedium!.copyWith(
        color: CasaColori.testoSecondarioCarta,
        fontSize: 16,
        height: 1.45,
        fontWeight: FontWeight.w500,
      );

  static String dettaglio(Attivita a, DateTime oggi) {
    final data = a.scadenza;
    final quando = a.fatta && a.fattaIl != null
        ? 'Completata il ${formattaDataBreve(a.fattaIl!)}'
        : data == null
        ? 'Senza scadenza'
        : giorniAllaScadenza(data, oggi) < 0
        ? 'In ritardo · ${formattaScadenza(data, oggi)}'
        : formattaScadenza(data, oggi);
    return [
      quando,
      if (a.inizioMinuti != null) 'dalle ${formattaOra(a.inizioMinuti!)}',
      if (a.fineMinuti != null) 'entro le ${formattaOra(a.fineMinuti!)}',
      if (a.priorita != null) 'Priorità ${a.priorita!.etichetta.toLowerCase()}',
    ].join(' · ');
  }

  /// Stesse larghezze, font e scala del contenuto effettivo del foglietto.
  static double altezza(
    BuildContext context,
    Attivita a,
    DateTime oggi,
    double larghezza,
  ) {
    final disponibile = math.max(
      1.0,
      larghezza -
          Spazi.m * 2 -
          Misure.areaMinima -
          Spazi.s -
          Spazi.xl -
          Spazi.xs,
    );
    double misura(String testo, TextStyle stile, {double spazioIcona = 0}) {
      final painter = TextPainter(
        text: TextSpan(text: testo, style: stile),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
      )..layout(maxWidth: math.max(1, disponibile - spazioIcona));
      final altezza = painter.height;
      painter.dispose();
      return altezza;
    }

    return math
        .max(
          _altezzaMinima,
          math.max(
                Misure.areaMinima,
                misura(a.titolo, titoloStyle(context), spazioIcona: Spazi.l) +
                    _distanzaTitoloScadenza +
                    math.max(
                      Spazi.l + Spazi.xs,
                      misura(
                        dettaglio(a, oggi),
                        dettaglioStyle(context),
                        spazioIcona: Spazi.l + Spazi.xs,
                      ),
                    ),
              ) +
              _paddingContenuto.vertical,
        )
        .ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final colori = CasaColori.postIt[indice % CasaColori.postIt.length];
    final forma = _FormaCarta(indice: indice);
    final scuro = Theme.of(context).brightness == Brightness.dark;
    final ritardo =
        !attivita.fatta &&
        attivita.scadenza != null &&
        giorniAllaScadenza(attivita.scadenza!, oggi) < 0;
    final stileDettaglio = dettaglioStyle(context)
        .copyWith(color: ritardo ? CasaColori.erroreCarta : null);
    return Stack(
      children: [
        DecoratedBox(
          decoration: ShapeDecoration(
            shape: forma,
            shadows: [
              BoxShadow(
                color: CasaColori.ombraCarta.withValues(
                  alpha: scuro ? 0.32 : 0.14,
                ),
                blurRadius: Spazi.m,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: c.ombra,
                blurRadius: Spazi.xs,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            shape: forma,
            clipBehavior: Clip.antiAlias,
            child: CustomPaint(
              foregroundPainter: _PiegaCarta(colori: colori, indice: indice),
              child: Ink(
                decoration: BoxDecoration(gradient: colori.superficie),
                child: InkWell(
                  onTap: onApri,
                  customBorder: forma,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: _altezzaMinima,
                    ),
                    child: Padding(
                      padding: _paddingContenuto,
                      child: Row(
                        children: [
                          SizedBox.square(
                            dimension: Misure.areaMinima,
                            child: Checkbox(
                              key: const Key('casella-attivita'),
                              value: attivita.fatta,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  Raggi.casella,
                                ),
                              ),
                              semanticLabel: attivita.fatta
                                  ? 'Completata: ${attivita.titolo}'
                                  : 'Segna come fatta: ${attivita.titolo}',
                              side: BorderSide(
                                color: CasaColori.chiaro.testoSecondario,
                                width: 2,
                              ),
                              checkColor: c.suPrimario,
                              fillColor: WidgetStateProperty.resolveWith(
                                (stati) => stati.contains(WidgetState.selected)
                                    ? c.primarioPieno
                                    : null,
                              ),
                              onChanged: attivita.fatta || onCompleta == null
                                  ? null
                                  : (_) => onCompleta!(),
                            ),
                          ),
                          const SizedBox(width: Spazi.s),
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(
                                    right: Spazi.l,
                                  ),
                                  child: Text(
                                    attivita.titolo,
                                    style: titoloStyle(context),
                                  ),
                                ),
                                const SizedBox(height: _distanzaTitoloScadenza),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        top: Spazi.xs,
                                      ),
                                      child: ExcludeSemantics(
                                        child: Icon(
                                          Icons.schedule_rounded,
                                          size: Spazi.l,
                                          color: stileDettaglio.color,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: Spazi.xs),
                                    Expanded(
                                      child: Text(
                                        dettaglio(attivita, oggi),
                                        style: stileDettaglio,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: Spazi.xs),
                          ExcludeSemantics(
                            child: SizedBox.square(
                              dimension: Spazi.xl,
                              child: CustomPaint(
                                painter: _FrecciaDettaglio(c.primarioPieno),
                              ),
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
        Positioned(
          top: 0,
          right: Spazi.xxl + Spazi.l,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: SizedBox.square(
                dimension: Spazi.xxl,
                child: CustomPaint(painter: _Puntina3D(colori)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Freccia vettoriale: resta visibile anche senza il font delle icone.
class _FrecciaDettaglio extends CustomPainter {
  const _FrecciaDettaglio(this.colore);

  final Color colore;

  @override
  void paint(Canvas canvas, Size size) {
    final freccia = Path()
      ..moveTo(size.width * 0.38, size.height * 0.2)
      ..lineTo(size.width * 0.65, size.height * 0.5)
      ..lineTo(size.width * 0.38, size.height * 0.8);
    canvas.drawPath(
      freccia,
      Paint()
        ..color = colore
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.1
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_FrecciaDettaglio oldDelegate) =>
      oldDelegate.colore != colore;
}

/// La sagoma inclina solo la carta, lasciando invariati layout e hit target.
/// Tutto resta nei limiti del widget, anche nella prima pagina del carosello.
class _FormaCarta extends OutlinedBorder {
  const _FormaCarta({required this.indice});

  final int indice;

  static double piega(Size size) => math.min(Spazi.xl, size.height * 0.3);

  static double inclinazione(int indice) => switch (indice % 3) {
    1 => 1,
    _ => -1,
  };

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    final w = rect.width;
    final h = rect.height;
    final r = math.min(Raggi.extra, h / 3);
    final f = piega(rect.size);
    final inclinata = inclinazione(indice);
    // La riserva superiore permette alla puntina di sporgere dalla carta.
    final sinistra = Spazi.s + (inclinata < 0 ? Spazi.xs : 0);
    final destra = Spazi.s + (inclinata > 0 ? Spazi.xs : 0);
    final fondoSinistra = h - (inclinata > 0 ? Spazi.xs : 0);
    final fondoDestra = h - (inclinata < 0 ? Spazi.xs : 0);
    return (Path()
          ..moveTo(r, sinistra)
          ..cubicTo(w * 0.35, sinistra + 1, w * 0.65, destra, w - r, destra)
          ..quadraticBezierTo(w, destra, w, destra + r)
          ..lineTo(w, fondoDestra - f)
          ..quadraticBezierTo(w, fondoDestra - f * 0.3, w - f, fondoDestra)
          ..cubicTo(
            w * 0.6,
            fondoDestra + 1,
            w * 0.35,
            fondoSinistra,
            r,
            fondoSinistra,
          )
          ..quadraticBezierTo(0, fondoSinistra, 0, fondoSinistra - r)
          ..lineTo(0, sinistra + r)
          ..quadraticBezierTo(0, sinistra, r, sinistra)
          ..close())
        .shift(rect.topLeft);
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  _FormaCarta copyWith({BorderSide? side}) => _FormaCarta(indice: indice);

  @override
  ShapeBorder scale(double t) => this;

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}
}

/// Il lembo risale con una curva a S: luce sul dorso, ombra sotto il ricciolo.
class _PiegaCarta extends CustomPainter {
  const _PiegaCarta({required this.colori, required this.indice});

  final ColoriPostIt colori;
  final int indice;

  @override
  void paint(Canvas canvas, Size size) {
    final f = _FormaCarta.piega(size);
    final dx = size.width;
    final dy =
        size.height - (_FormaCarta.inclinazione(indice) < 0 ? Spazi.xs : 0);
    final rect = Rect.fromLTWH(dx - f * 1.6, dy - f * 1.3, f * 1.6, f * 1.3);
    final lembo = Path()
      ..moveTo(dx - f * 1.6, dy)
      ..cubicTo(
        dx - f * 0.38,
        dy - f * 0.06,
        dx - f * 1.08,
        dy - f * 1.28,
        dx - f * 0.58,
        dy - f * 1.02,
      )
      ..cubicTo(
        dx - f * 0.28,
        dy - f * 0.88,
        dx - f * 0.16,
        dy - f * 0.83,
        dx,
        dy - f,
      )
      ..quadraticBezierTo(dx, dy - f * 0.3, dx - f, dy)
      ..close();
    canvas.save();
    canvas.clipPath(
      _FormaCarta(indice: indice).getOuterPath(Offset.zero & size),
    );
    canvas.drawPath(
      lembo.shift(const Offset(-1, -1)),
      Paint()
        ..color = colori.puntinaScura.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawPath(
      lembo,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colori.cartaChiara,
            CasaColori.riflessoCarta,
            colori.cartaChiara,
            colori.cartaScura,
            colori.puntina.withValues(alpha: 0.65),
          ],
          stops: const [0, 0.32, 0.5, 0.76, 1],
        ).createShader(rect),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PiegaCarta oldDelegate) =>
      oldDelegate.colori != colori || oldDelegate.indice != indice;
}

/// Puntina obliqua con testa bombata, collo, base e ago metallico.
/// Disegno vettoriale: nessun asset mancante e resa nitida a ogni densità.
class _Puntina3D extends CustomPainter {
  const _Puntina3D(this.colori);

  final ColoriPostIt colori;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 32, size.height / 32);
    canvas.drawOval(
      const Rect.fromLTWH(9, 19, 23, 11),
      Paint()
        ..color = CasaColori.ombraCarta.withValues(alpha: 0.32)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    canvas.drawLine(
      const Offset(11, 22),
      const Offset(7, 29),
      Paint()
        ..color = CasaColori.metalloPuntina
        ..strokeWidth = 1.7
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawLine(
      const Offset(10.5, 22),
      const Offset(6.8, 28),
      Paint()
        ..color = CasaColori.riflessoCarta.withValues(alpha: 0.65)
        ..strokeWidth = 0.6,
    );

    // La base ellittica e il collo condividono la stessa direzione di luce.
    const base = Rect.fromLTWH(4, 11, 20, 17);
    canvas.drawOval(
      base,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.55, -0.65),
          radius: 1.05,
          colors: [colori.puntinaChiara, colori.puntina, colori.puntinaScura],
          stops: const [0, 0.52, 1],
        ).createShader(base),
    );
    final collo = Path()
      ..moveTo(14, 7)
      ..quadraticBezierTo(15, 14, 9, 18)
      ..quadraticBezierTo(12, 24, 20, 22)
      ..quadraticBezierTo(19, 15, 25, 10)
      ..close();
    canvas.drawPath(
      collo,
      Paint()
        ..shader = LinearGradient(
          colors: [colori.puntinaChiara, colori.puntina, colori.puntinaScura],
        ).createShader(const Rect.fromLTWH(9, 7, 16, 17)),
    );

    const testa = Rect.fromLTWH(12, 0, 17, 16);
    canvas.drawOval(
      testa.shift(const Offset(0, 1)),
      Paint()
        ..color = colori.puntinaScura.withValues(alpha: 0.28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.3),
    );
    canvas.drawOval(
      testa,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.5, -0.55),
          radius: 1.1,
          colors: [colori.puntinaChiara, colori.puntina, colori.puntinaScura],
          stops: const [0, 0.62, 1],
        ).createShader(testa),
    );
    canvas.drawOval(
      const Rect.fromLTWH(14.5, 1.8, 7, 3.5),
      Paint()
        ..color = CasaColori.riflessoCarta.withValues(alpha: 0.34)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.7),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Puntina3D oldDelegate) => oldDelegate.colori != colori;
}
