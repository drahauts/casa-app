import 'dart:async';

import 'package:flutter/material.dart';

import '../colori.dart';
import '../immagini.dart';

/// Parametri condivisi per entrare in un ambiente digitale di Casa.
class IngressoModulo {
  const IngressoModulo({
    required this.immagine,
    this.durata = const Duration(milliseconds: 400),
    this.durataRitorno = const Duration(milliseconds: 160),
    this.curva = Curves.easeInOutCubic,
    this.curvaIcona = Curves.easeOutCubic,
    this.dimensioneIcona = 144,
  }) : assert(dimensioneIcona > 0);

  final String immagine;
  final Duration durata;
  final Duration durataRitorno;
  final Curve curva;
  final Curve curvaIcona;
  final double dimensioneIcona;
}

/// Mantiene montate entrambe le schermate, senza possedere la navigazione.
/// Il chiamante cambia [attivo] insieme alla propria cronologia: nessuna attesa
/// prima di aprire [destinazione], nessuna nuova route e nessun dato ricreato.
class TransizioneModulo extends StatefulWidget {
  const TransizioneModulo({
    super.key,
    required this.ingresso,
    required this.attivo,
    required this.origine,
    required this.destinazione,
  });

  final IngressoModulo ingresso;
  final bool attivo;
  final Widget origine;
  final Widget destinazione;

  @override
  State<TransizioneModulo> createState() => _TransizioneModuloState();
}

class _TransizioneModuloState extends State<TransizioneModulo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _origine;
  late Animation<double> _destinazione;
  late Animation<double> _icona;
  late Animation<double> _scala;
  bool _movimentoRidotto = false;
  ImageProvider? _immaginePrecaricata;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      value: widget.attivo ? 1 : 0,
      duration: widget.ingresso.durata,
      reverseDuration: widget.ingresso.durataRitorno,
    )..addStatusListener(_statoCambiato);
    _configura();
  }

  void _configura() {
    final ingresso = widget.ingresso;
    _controller.duration = ingresso.durata;
    _controller.reverseDuration = ingresso.durataRitorno;
    _origine = _controller
        .drive(CurveTween(curve: Interval(0, 0.65, curve: ingresso.curva)))
        .drive(Tween(begin: 1.0, end: 0.0));
    _destinazione = _controller.drive(
      CurveTween(curve: Interval(0.15, 1, curve: ingresso.curva)),
    );
    _icona = _controller.drive(
      TweenSequence<double>([
        TweenSequenceItem(
          tween: Tween(
            begin: 0.0,
            end: 1.0,
          ).chain(CurveTween(curve: ingresso.curvaIcona)),
          weight: 22,
        ),
        TweenSequenceItem(tween: ConstantTween(1.0), weight: 28),
        TweenSequenceItem(
          tween: Tween(
            begin: 1.0,
            end: 0.0,
          ).chain(CurveTween(curve: ingresso.curva)),
          weight: 50,
        ),
      ]),
    );
    _scala = _controller
        .drive(CurveTween(curve: ingresso.curvaIcona))
        .drive(Tween(begin: 0.96, end: 1.12));
  }

  void _statoCambiato(AnimationStatus _) {
    // Solo inizio/fine: i frame aggiornano Fade/ScaleTransition, non le pagine.
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _movimentoRidotto = MediaQuery.disableAnimationsOf(context);
    if (_movimentoRidotto) _controller.value = widget.attivo ? 1 : 0;
    _precaricaIcona();
  }

  void _precaricaIcona() {
    final ingresso = widget.ingresso;
    final pixel =
        (ingresso.dimensioneIcona * MediaQuery.devicePixelRatioOf(context))
            .ceil();
    final immagine = ResizeImage.resizeIfNeeded(
      pixel,
      null,
      AssetImage(ingresso.immagine),
    );
    if (_immaginePrecaricata == immagine) return;
    _immaginePrecaricata = immagine;
    // Stessa chiave cache di ImmagineIcona; non blocca mai l'apertura.
    unawaited(precacheImage(immagine, context, onError: (_, _) {}));
  }

  @override
  void didUpdateWidget(TransizioneModulo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ingresso != widget.ingresso) {
      _configura();
      _precaricaIcona();
    }
    if (oldWidget.attivo == widget.attivo) return;
    if (_movimentoRidotto) {
      _controller.value = widget.attivo ? 1 : 0;
    } else if (widget.attivo) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inCorso = _controller.isAnimating;
    final mostraOrigine = !widget.attivo || inCorso;
    final mostraDestinazione = widget.attivo || inCorso;
    return ColoredBox(
      color: CasaColori.of(context).sfondo,
      child: AbsorbPointer(
        absorbing: inCorso,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Offstage(
              offstage: !mostraOrigine,
              child: TickerMode(
                enabled: mostraOrigine,
                child: ExcludeFocus(
                  excluding: widget.attivo || inCorso,
                  child: ExcludeSemantics(
                    excluding: widget.attivo || inCorso,
                    child: FadeTransition(
                      key: const Key('modulo-origine'),
                      opacity: _origine,
                      child: RepaintBoundary(child: widget.origine),
                    ),
                  ),
                ),
              ),
            ),
            Offstage(
              offstage: !mostraDestinazione,
              child: TickerMode(
                enabled: mostraDestinazione,
                child: ExcludeFocus(
                  excluding: !widget.attivo || inCorso,
                  child: ExcludeSemantics(
                    excluding: !widget.attivo || inCorso,
                    child: FadeTransition(
                      key: const Key('modulo-destinazione'),
                      opacity: _destinazione,
                      child: RepaintBoundary(child: widget.destinazione),
                    ),
                  ),
                ),
              ),
            ),
            if (inCorso && widget.attivo && !_movimentoRidotto)
              IgnorePointer(
                child: ExcludeSemantics(
                  child: Center(
                    child: FadeTransition(
                      opacity: _icona,
                      child: ScaleTransition(
                        scale: _scala,
                        child: SizedBox.square(
                          key: const Key('icona-ingresso-modulo'),
                          dimension: widget.ingresso.dimensioneIcona,
                          child: RepaintBoundary(
                            child: ImmagineIcona.illustrata(
                              widget.ingresso.immagine,
                              dimensione: widget.ingresso.dimensioneIcona,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
