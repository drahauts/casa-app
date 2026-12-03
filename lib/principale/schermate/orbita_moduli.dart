import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../ui/kit.dart';

/// Dove stanno il centro e i moduli dell'orbita, in coordinate locali.
class GeometriaOrbita {
  const GeometriaOrbita({
    required this.altezza,
    required this.centro,
    required this.moduli,
    required this.centroEllisse,
    required this.raggioX,
    required this.raggioY,
    required this.angoli,
  });

  final double altezza;
  final Rect centro;
  final List<Rect> moduli;
  final Offset centroEllisse;
  final double raggioX;
  final double raggioY;

  /// L'angolo di ogni modulo sull'ellisse (radianti, 0 = destra, y verso il basso).
  final List<double> angoli;
}

/// Calcola l'orbita: il centro in mezzo e i [moduli] (le loro misure) su
/// un'ellisse, in senso orario a partire dall'alto a sinistra (con un numero
/// dispari di moduli, uno sta in basso al centro).
///
/// Il raggio orizzontale è il più grande che tiene ogni modulo dentro
/// [larghezza]. L'altezza parte da un valore proporzionato alla larghezza e
/// cresce finché nessun elemento ne tocca un altro: con testo grande o schermi
/// stretti l'orbita si allunga, non si sovrappone.
GeometriaOrbita calcolaOrbita({
  required double larghezza,
  required List<Size> moduli,
  required Size centro,
  double spazio = Spazi.s,
}) {
  assert(moduli.isNotEmpty);
  final numero = moduli.length;
  final angoli = _angoli(numero);
  final raggioX = _raggioX(larghezza, moduli, angoli);
  final altezzaModulo = moduli.map((m) => m.height).fold(0.0, math.max);

  GeometriaOrbita con(double altezza) {
    final centroEllisse = Offset(larghezza / 2, altezza / 2);
    final raggioY = math.max(0.0, (altezza - altezzaModulo) / 2);
    return GeometriaOrbita(
      altezza: altezza,
      centro: Rect.fromCenter(
        center: centroEllisse,
        width: centro.width,
        height: centro.height,
      ),
      moduli: [
        for (var i = 0; i < numero; i++)
          Rect.fromCenter(
            center:
                centroEllisse +
                Offset(
                  raggioX * math.cos(angoli[i]),
                  raggioY * math.sin(angoli[i]),
                ),
            width: moduli[i].width,
            height: moduli[i].height,
          ),
      ],
      centroEllisse: centroEllisse,
      raggioX: raggioX,
      raggioY: raggioY,
      angoli: angoli,
    );
  }

  bool libera(GeometriaOrbita orbita) {
    final tutti = [
      for (final r in [orbita.centro, ...orbita.moduli])
        r.inflate(spazio / 2),
    ];
    for (var i = 0; i < tutti.length; i++) {
      for (var j = i + 1; j < tutti.length; j++) {
        if (tutti[i].overlaps(tutti[j])) return false;
      }
    }
    return true;
  }

  var altezza = larghezza * 0.72;
  final limite = larghezza * 4 + centro.height + 2 * altezzaModulo;
  var orbita = con(altezza);
  while (!libera(orbita) && altezza < limite) {
    altezza += Spazi.xs;
    orbita = con(altezza);
  }
  return _senzaSpazioSopra(orbita);
}

/// La larghezza massima del centro perché non tocchi i moduli ai lati
/// (quelli quasi all'altezza del centro, come Archivio e Persone).
double larghezzaLiberaAlCentro({
  required double larghezza,
  required List<Size> moduli,
  double spazio = Spazi.s,
}) {
  final angoli = _angoli(moduli.length);
  final raggioX = _raggioX(larghezza, moduli, angoli);
  var meta = larghezza / 2;
  for (var i = 0; i < moduli.length; i++) {
    final coseno = math.cos(angoli[i]).abs();
    if (coseno < 0.8) continue;
    meta = math.min(meta, raggioX * coseno - moduli[i].width / 2 - spazio);
  }
  return math.max(0.0, 2 * meta);
}

List<double> _angoli(int numero) {
  final passo = 2 * math.pi / numero;
  final inizio = math.pi / 2 + passo * ((numero - 1) ~/ 2);
  return [for (var i = 0; i < numero; i++) inizio + passo * i];
}

/// Il raggio orizzontale più grande che tiene ogni modulo dentro [larghezza].
double _raggioX(double larghezza, List<Size> moduli, List<double> angoli) {
  var raggioX = larghezza / 2;
  for (var i = 0; i < moduli.length; i++) {
    final coseno = math.cos(angoli[i]).abs();
    if (coseno < 1e-6) continue;
    final massimo = (larghezza - moduli[i].width) / 2 / coseno;
    raggioX = math.min(raggioX, math.max(0.0, massimo));
  }
  return raggioX;
}

/// Toglie la fascia vuota sopra il primo elemento (o sopra l'ellisse e i suoi
/// puntini, se sporgono di più): l'orbita comincia dove comincia il contenuto.
GeometriaOrbita _senzaSpazioSopra(GeometriaOrbita orbita) {
  final cimaEllisse = orbita.centroEllisse.dy - orbita.raggioY - Spazi.s;
  final cima = [
    cimaEllisse,
    orbita.centro.top,
    for (final m in orbita.moduli) m.top,
  ].reduce(math.min);
  if (cima <= 0) return orbita;
  final su = Offset(0, -cima);
  return GeometriaOrbita(
    altezza: orbita.altezza - cima,
    centro: orbita.centro.shift(su),
    moduli: [for (final m in orbita.moduli) m.shift(su)],
    centroEllisse: orbita.centroEllisse + su,
    raggioX: orbita.raggioX,
    raggioY: orbita.raggioY,
    angoli: orbita.angoli,
  );
}

/// Un modulo nell'orbita: illustrazione 3D con etichetta, senza card.
class ModuloOrbita {
  const ModuloOrbita({
    required this.titolo,
    required this.immagine,
    required this.onTap,
    this.feedbackTocco = false,
  });

  final String titolo;
  final String immagine;
  final VoidCallback onTap;

  /// La leggera compressione al tocco, per i moduli che aprono una destinazione.
  final bool feedbackTocco;
}

/// La Casa attiva al centro e i moduli condivisi disposti su un'ellisse.
///
/// I moduli vanno passati in senso orario a partire dall'alto a sinistra.
/// La Casa al centro è decorativa: non si tocca.
class OrbitaModuli extends StatelessWidget {
  const OrbitaModuli({
    super.key,
    required this.nomeCasa,
    required this.moduli,
  });

  final String nomeCasa;
  final List<ModuloOrbita> moduli;

  @override
  Widget build(BuildContext context) {
    final testi = Theme.of(context).textTheme;
    final scala = MediaQuery.textScalerOf(context);
    final stileModulo = testi.titleSmall!;
    final stileCasa = testi.titleMedium!;
    return LayoutBuilder(
      builder: (context, vincoli) {
        final larghezza = vincoli.maxWidth;

        double misura(String testo, TextStyle stile, {double? max, int? righe}) {
          final pittore = TextPainter(
            text: TextSpan(text: testo, style: stile),
            textDirection: Directionality.of(context),
            textScaler: scala,
            maxLines: righe,
          )..layout(maxWidth: max ?? double.infinity);
          final risultato = max == null ? pittore.width : pittore.height;
          pittore.dispose();
          return risultato;
        }

        // Ogni modulo è largo quanto la sua etichetta, entro un tetto: oltre,
        // l'etichetta si riduce invece di schiacciare l'orbita.
        final icona = (larghezza * 0.23).clamp(
          Misure.areaMinima,
          Misure.iconaOrbitaMassima,
        );
        final tetto = math.max(icona + Spazi.s, larghezza * 0.3);
        final altezzaEtichetta = misura('Ag', stileModulo, max: tetto);
        final misureModuli = [
          for (final m in moduli)
            Size(
              (misura(m.titolo, stileModulo) + Spazi.m).clamp(
                icona + Spazi.s,
                tetto,
              ),
              icona + Spazi.xs + altezzaEtichetta + Spazi.s,
            ),
        ];

        // La Casa non supera lo spazio tra i moduli laterali: altrimenti
        // l'orbita dovrebbe allungarsi molto per non sovrapporli.
        final casa = math.min(
          (larghezza * 0.36).clamp(
            Misure.casaOrbitaMinima,
            Misure.casaOrbitaMassima,
          ),
          math.max(
            Misure.areaMinima,
            larghezzaLiberaAlCentro(larghezza: larghezza, moduli: misureModuli),
          ),
        );
        final altezzaNome = misura(nomeCasa, stileCasa, max: casa, righe: 2);
        final centro = Size(casa, casa + Spazi.xs + altezzaNome);

        final orbita = calcolaOrbita(
          larghezza: larghezza,
          moduli: misureModuli,
          centro: centro,
        );

        return SizedBox(
          key: const Key('orbita-moduli'),
          width: larghezza,
          height: orbita.altezza,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _Ellisse(
                    orbita: orbita,
                    colori: CasaColori.of(context),
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: orbita.centro,
                child: _CasaCentrale(nome: nomeCasa, dimensione: casa),
              ),
              for (var i = 0; i < moduli.length; i++)
                Positioned.fromRect(
                  rect: orbita.moduli[i],
                  child: _Modulo(modulo: moduli[i], icona: icona),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _CasaCentrale extends StatelessWidget {
  const _CasaCentrale({required this.nome, required this.dimensione});

  final String nome;
  final double dimensione;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    return Column(
      key: const Key('casa-centrale'),
      children: [
        SizedBox(
          height: dimensione,
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // Il piccolo alone su cui si appoggia la Casa.
              Container(
                width: dimensione * 1.25,
                height: dimensione * 0.22,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(
                    Radius.elliptical(dimensione * 0.625, dimensione * 0.11),
                  ),
                  gradient: RadialGradient(
                    colors: [
                      c.alonePiu.withValues(alpha: 0.3),
                      c.primario.withValues(alpha: 0.04),
                    ],
                  ),
                  border: Border.all(color: c.primario.withValues(alpha: 0.2)),
                  boxShadow: [
                    BoxShadow(
                      color: c.alonePiu.withValues(alpha: 0.2),
                      blurRadius: Spazi.xl,
                    ),
                  ],
                ),
              ),
              ImmagineIcona.illustrata(
                Immagini.casa,
                dimensione: dimensione * 0.92,
              ),
            ],
          ),
        ),
        const SizedBox(height: Spazi.xs),
        Text(
          nome,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}

class _Modulo extends StatefulWidget {
  const _Modulo({required this.modulo, required this.icona});

  final ModuloOrbita modulo;
  final double icona;

  @override
  State<_Modulo> createState() => _ModuloState();
}

class _ModuloState extends State<_Modulo> {
  bool _compresso = false;

  void _comprimi() {
    if (!widget.modulo.feedbackTocco ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    if (!_compresso) setState(() => _compresso = true);
  }

  void _rilascia() {
    if (_compresso) setState(() => _compresso = false);
  }

  void _tocca() {
    _comprimi();
    widget.modulo.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final modulo = widget.modulo;
    final contenuto = Semantics(
      button: true,
      label: modulo.titolo,
      onTap: _tocca,
      excludeSemantics: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: Key('modulo-${modulo.titolo}'),
          onTap: _tocca,
          borderRadius: BorderRadius.circular(Raggi.extra),
          child: Padding(
            padding: const EdgeInsets.only(bottom: Spazi.s),
            child: Column(
              children: [
                SizedBox.square(
                  dimension: widget.icona,
                  child: Center(
                    child: ImmagineIcona.illustrata(
                      modulo.immagine,
                      dimensione: widget.icona,
                    ),
                  ),
                ),
                const SizedBox(height: Spazi.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    modulo.titolo,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!modulo.feedbackTocco) return contenuto;
    final ridotto = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) => _comprimi(),
      onPointerCancel: (_) => _rilascia(),
      child: AnimatedScale(
        scale: _compresso && !ridotto ? 0.95 : 1,
        duration: ridotto ? Duration.zero : Movimento.tocco,
        curve: Movimento.curva,
        onEnd: _rilascia,
        child: contenuto,
      ),
    );
  }
}

/// L'ellisse sottile che collega i moduli, con un puntino luminoso tra due
/// moduli vicini.
class _Ellisse extends CustomPainter {
  const _Ellisse({required this.orbita, required this.colori});

  final GeometriaOrbita orbita;
  final CasaColori colori;

  @override
  void paint(Canvas canvas, Size size) {
    final ellisse = Rect.fromCenter(
      center: orbita.centroEllisse,
      width: orbita.raggioX * 2,
      height: orbita.raggioY * 2,
    );
    canvas.drawOval(
      ellisse,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = colori.primario.withValues(alpha: 0.28),
    );
    final mezzoPasso = orbita.angoli.length > 1
        ? (orbita.angoli[1] - orbita.angoli[0]) / 2
        : 0.0;
    final alone = Paint()
      ..color = colori.alonePiu.withValues(alpha: 0.45)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final puntino = Paint()..color = colori.primario.withValues(alpha: 0.85);
    for (final angolo in orbita.angoli) {
      final a = angolo + mezzoPasso;
      final p =
          orbita.centroEllisse +
          Offset(orbita.raggioX * math.cos(a), orbita.raggioY * math.sin(a));
      canvas.drawCircle(p, 5, alone);
      canvas.drawCircle(p, 2.5, puntino);
    }
  }

  @override
  bool shouldRepaint(_Ellisse vecchia) =>
      vecchia.orbita != orbita || vecchia.colori != colori;
}
