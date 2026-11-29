import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ui/base/sfondo_casa.dart';
import '../ui/tokens.dart';

/// Schermata di avvio: le funzioni di casa convergono nell'abitazione.
class SplashCasa extends StatefulWidget {
  const SplashCasa({
    super.key,
    required this.caricamentoInCorso,
    required this.onAnimazioneCompletata,
    this.animazioneGiaCompletata = false,
  });

  final bool caricamentoInCorso;
  final VoidCallback onAnimazioneCompletata;
  final bool animazioneGiaCompletata;

  @override
  State<SplashCasa> createState() => _SplashCasaState();
}

class _SplashIcona {
  const _SplashIcona({
    required this.nome,
    required this.asset,
    required this.lato,
    required this.angolo,
    required this.arco,
  });

  final String nome;
  final String asset;
  final double lato;
  final double angolo;
  final double arco;
}

class _SplashCasaState extends State<SplashCasa> with TickerProviderStateMixin {
  static const _casa = 'assets/icon/casa_house.png';
  static const _rapportoCasa = 431 / 393;
  static const _cacheWidthCasa = 1050;
  static const _cacheWidthIcona = 280;
  static final _scalaIcona = Tween<double>(begin: 1, end: 0.40);
  static const _latoICona = 160.0;
  static const _icone = [
    _SplashIcona(
      nome: 'wallet',
      asset: 'assets/icon/wallet.png',
      lato: _latoICona,
      angolo: -0.28,
      arco: -42,
    ),
    _SplashIcona(
      nome: 'water',
      asset: 'assets/icon/water.png',
      lato: _latoICona,
      angolo: 0.22,
      arco: 38,
    ),
    _SplashIcona(
      nome: 'fire',
      asset: 'assets/icon/fire.png',
      lato: _latoICona,
      angolo: -0.18,
      arco: 46,
    ),
    _SplashIcona(
      nome: 'luce',
      asset: 'assets/icon/luce.png',
      lato: _latoICona,
      angolo: 0.3,
      arco: -36,
    ),
    _SplashIcona(
      nome: 'condominio',
      asset: 'assets/icon/condominio.png',
      lato: _latoICona,
      angolo: -0.24,
      arco: 42,
    ),
    _SplashIcona(
      nome: 'Wi‑Fi',
      asset: 'assets/icon/Wi‑Fi.png',
      lato: _latoICona,
      angolo: 0.2,
      arco: -44,
    ),
    _SplashIcona(
      nome: 'calenar',
      asset: 'assets/icon/calenar.png',
      lato: _latoICona,
      angolo: -0.3,
      arco: 34,
    ),
    _SplashIcona(
      nome: 'receipe',
      asset: 'assets/icon/receipe.png',
      lato: _latoICona,
      angolo: 0.25,
      arco: -38,
    ),
  ];

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );
  late final AnimationController _ambienteController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );
  late final CurvedAnimation _ingressoCasa = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.24, curve: Curves.easeOutBack),
  );
  var _precaricata = false;
  var _completata = false;
  var _riduciMovimento = false;
  var _notificata = false;

  @override
  void initState() {
    super.initState();
    _completata = widget.animazioneGiaCompletata;
    _controller.addStatusListener(_statoAnimazione);
    if (_completata) _controller.value = 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final riduci = MediaQuery.disableAnimationsOf(context);
    if (riduci != _riduciMovimento) {
      _riduciMovimento = riduci;
      if (riduci) {
        _controller.value = 1;
        _finisciAnimazione();
      }
    }
    if (!_precaricata) {
      _precaricata = true;
      _precaricaAsset();
    }
    if (!_riduciMovimento && !_completata && !_controller.isAnimating) {
      _controller.forward();
    }
    if (_completata) _notificaCompletamento();
  }

  @override
  void didUpdateWidget(covariant SplashCasa oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_completata) return;
    if (widget.caricamentoInCorso && !_riduciMovimento) {
      if (!_ambienteController.isAnimating) {
        _ambienteController.repeat(reverse: true);
      }
    } else if (_ambienteController.isAnimating) {
      _ambienteController.stop();
    }
  }

  Future<void> _precaricaAsset() async {
    try {
      await Future.wait([
        precacheImage(
          ResizeImage(const AssetImage(_casa), width: _cacheWidthCasa),
          context,
        ),
        for (final icona in _icone)
          precacheImage(
            ResizeImage(AssetImage(icona.asset), width: _cacheWidthIcona),
            context,
          ),
      ]);
    } catch (_) {
      // Image.asset mostra comunque il suo stato d'errore senza bloccare l'avvio.
    }
    if (!mounted) return;
    if (_riduciMovimento) {
      _controller.value = 1;
      _finisciAnimazione();
    }
  }

  void _statoAnimazione(AnimationStatus stato) {
    if (stato == AnimationStatus.completed) _finisciAnimazione();
  }

  void _finisciAnimazione() {
    if (!_completata) {
      setState(() => _completata = true);
      if (widget.caricamentoInCorso && !_riduciMovimento) {
        _ambienteController.repeat(reverse: true);
      }
    }
    _notificaCompletamento();
  }

  void _notificaCompletamento() {
    if (_notificata) return;
    _notificata = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onAnimazioneCompletata();
    });
  }

  @override
  void dispose() {
    _ingressoCasa.dispose();
    _controller.dispose();
    _ambienteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SfondoCasa(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final larghezza = math
                  .min(430.0, constraints.maxWidth * 0.86)
                  .toDouble();
              final altezza = math
                  .min(393.0, constraints.maxHeight * 0.56)
                  .toDouble();
              final larghezzaCasa = math
                  .min(larghezza, altezza * _rapportoCasa)
                  .toDouble();
              final altezzaCasa = larghezzaCasa / _rapportoCasa;

              return AnimatedBuilder(
                animation: Listenable.merge([_controller, _ambienteController]),
                builder: (context, _) =>
                    _contenuto(constraints.biggest, larghezzaCasa, altezzaCasa),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _contenuto(Size schermo, double larghezzaCasa, double altezzaCasa) {
    final centroCasa = Offset(schermo.width / 2, schermo.height / 2);
    final sinistraCasa = centroCasa.dx - larghezzaCasa / 2;
    final sopraCasa = centroCasa.dy - altezzaCasa / 2;
    final porta = Offset(
      sinistraCasa + larghezzaCasa * 0.52,
      sopraCasa + altezzaCasa * 0.78,
    );
    final ingressoCasa = _ingressoCasa.value;
    final opacitaCasa = ingressoCasa.clamp(0.0, 1.0).toDouble();
    final pulsazione = _completata ? _ambienteController.value : 0.0;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: sinistraCasa,
          top: sopraCasa,
          width: larghezzaCasa,
          height: altezzaCasa,
          child: Transform.scale(
            scale: 0.86 + ingressoCasa * 0.14 + pulsazione * 0.012,
            child: Opacity(
              opacity: _completata ? 1 : opacitaCasa,
              child: Semantics(
                label: _completata
                    ? 'Casa costruita'
                    : 'Costruzione della casa',
                image: true,
                child: Image.asset(
                  _casa,
                  key: const ValueKey('casa-splash'),
                  cacheWidth: _cacheWidthCasa,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
        ),
        if (!_completata)
          for (var i = 0; i < _icone.length; i++)
            _iconaInVolo(i, schermo, porta),
        if (widget.caricamentoInCorso) ...[
          Positioned(
            left: 0,
            right: 0,
            bottom: math
                .max(Spazi.xl, (schermo.height - altezzaCasa) / 2 - 42)
                .toDouble(),
            child: Center(
              child: Semantics(
                label: 'Caricamento dell’app in corso',
                liveRegion: true,
                child: const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _iconaInVolo(int indice, Size schermo, Offset porta) {
    final icona = _icone[indice];
    final inizio = 0.22 + indice * 0.085;
    final fine = math.min(0.99, inizio + 0.31).toDouble();
    final progresso = Interval(
      inizio,
      fine,
      curve: Curves.easeInCubic,
    ).transform(_controller.value);
    final margine = icona.lato + 18;
    final partenze = <Offset>[
      Offset(-margine, schermo.height * 0.18),
      Offset(schermo.width + margine, schermo.height * 0.22),
      Offset(-margine, schermo.height * 0.56),
      Offset(schermo.width + margine, schermo.height * 0.48),
      Offset(-margine, schermo.height * 0.82),
      Offset(schermo.width + margine, schermo.height * 0.8),
      Offset(schermo.width * 0.22, -margine),
      Offset(schermo.width * 0.82, -margine),
    ];
    final partenza = partenze[indice];
    final x = partenza.dx + (porta.dx - partenza.dx) * progresso;
    final yBase = partenza.dy + (porta.dy - partenza.dy) * progresso;
    final y = yBase + math.sin(progresso * math.pi) * icona.arco;
    final opacita = _controller.value < inizio
        ? 0.0
        : (1 - Curves.easeIn.transform(progresso)).clamp(0.0, 1.0).toDouble();
    final scala = _scalaIcona.transform(progresso);
    final rotazione = icona.angolo * (1 - progresso);

    // L'icona resta fuori dal bordo finché non inizia il suo turno.
    final left = _controller.value < inizio ? partenza.dx : x;
    final top = _controller.value < inizio ? partenza.dy : y;
    return Positioned(
      left: left - icona.lato / 2,
      top: top - icona.lato / 2,
      width: icona.lato,
      height: icona.lato,
      child: Opacity(
        opacity: opacita,
        child: Transform.rotate(
          angle: rotazione,
          child: Transform.scale(
            scale: scala,
            child: Image.asset(
              icona.asset,
              key: ValueKey('icona-avvio-${icona.nome}'),
              cacheWidth: _cacheWidthIcona,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}
