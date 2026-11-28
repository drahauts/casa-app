import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../ui/base/sfondo_casa.dart';
import '../ui/tokens.dart';

/// Schermata introduttiva: riproduce la GIF una volta e poi conserva il PNG.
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

class _SplashCasaState extends State<SplashCasa>
    with SingleTickerProviderStateMixin {
  static const _gif = 'assets/casa_house_build_splash.gif';
  static const _png = 'assets/casa_house.png';
  static const _larghezzaOriginale = 431.0;
  static const _altezzaOriginale = 393.0;

  final List<ui.Image> _fotogrammi = [];
  final List<Duration> _durateFotogrammi = [];
  late final Ticker _ticker = createTicker(_avanzaFotogrammi);
  ui.Codec? _codec;
  var _indiceFotogramma = -1;
  var _ultimoTick = Duration.zero;
  var _tempoFotogramma = Duration.zero;
  var _avviata = false;
  var _riduciMovimento = false;
  var _completata = false;
  var _notificata = false;

  @override
  void initState() {
    super.initState();
    _completata = widget.animazioneGiaCompletata;
    _avviata = _completata;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_completata) {
      _notificaCompletamentoDopoIlFrame();
      return;
    }
    final riduci = MediaQuery.disableAnimationsOf(context);
    if (riduci == _riduciMovimento && _avviata) return;
    _riduciMovimento = riduci;

    if (riduci) {
      _avviata = true;
      _completata = true;
      if (_ticker.isActive) _ticker.stop();
      _codec?.dispose();
      _codec = null;
      _indiceFotogramma = -1;
      _notificaCompletamentoDopoIlFrame();
    } else if (!_avviata) {
      _avviata = true;
      _riproduciUnaVolta();
    }
  }

  Future<void> _riproduciUnaVolta() async {
    ui.Codec? codec;
    try {
      final dati = await rootBundle.load(_gif);
      if (!mounted || _riduciMovimento) return;
      codec = await ui.instantiateImageCodec(
        dati.buffer.asUint8List(dati.offsetInBytes, dati.lengthInBytes),
      );
      _codec = codec;

      for (var i = 0; i < codec.frameCount; i++) {
        if (!mounted || _riduciMovimento) return;
        final frame = await codec.getNextFrame();
        if (!mounted || _riduciMovimento) {
          frame.image.dispose();
          return;
        }

        _fotogrammi.add(frame.image);
        _durateFotogrammi.add(frame.duration);
      }

      if (mounted && !_riduciMovimento && _fotogrammi.isNotEmpty) {
        setState(() => _indiceFotogramma = 0);
        _ticker.start();
      }
    } catch (_) {
      if (mounted) _completaAnimazione();
    } finally {
      codec?.dispose();
      if (identical(_codec, codec)) _codec = null;
    }
  }

  void _avanzaFotogrammi(Duration tempoTotale) {
    if (!mounted || _durateFotogrammi.isEmpty) return;
    _tempoFotogramma += tempoTotale - _ultimoTick;
    _ultimoTick = tempoTotale;

    while (_tempoFotogramma >= _durateFotogrammi[_indiceFotogramma]) {
      _tempoFotogramma -= _durateFotogrammi[_indiceFotogramma];
      if (_indiceFotogramma == _fotogrammi.length - 1) {
        _completaAnimazione();
        return;
      }
      setState(() => _indiceFotogramma++);
    }
  }

  void _completaAnimazione() {
    if (_completata) return;
    _ticker.stop();
    setState(() {
      _completata = true;
      _indiceFotogramma = -1;
    });
    _notificaCompletamentoDopoIlFrame();
  }

  void _notificaCompletamentoDopoIlFrame() {
    if (_notificata) return;
    _notificata = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onAnimazioneCompletata();
    });
  }

  @override
  void dispose() {
    _ticker.dispose();
    _codec?.dispose();
    for (final fotogramma in _fotogrammi) {
      fotogramma.dispose();
    }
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
              final larghezza = math.min(430.0, constraints.maxWidth * 0.84);
              final altezza = math.min(393.0, constraints.maxHeight * 0.58);
              final larghezzaImmagine = math.min(
                larghezza,
                altezza * _larghezzaOriginale / _altezzaOriginale,
              );
              final altezzaImmagine =
                  larghezzaImmagine * _altezzaOriginale / _larghezzaOriginale;

              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      key: const ValueKey('casa-splash'),
                      width: larghezzaImmagine,
                      height: altezzaImmagine,
                      child: _immagine,
                    ),
                    if (widget.caricamentoInCorso) ...[
                      const SizedBox(height: Spazi.xl),
                      Semantics(
                        label: 'Caricamento dell’app in corso',
                        liveRegion: true,
                        child: const SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget get _immagine {
    if (_completata || _fotogrammi.isEmpty) {
      return Semantics(
        label: 'Casa costruita',
        image: true,
        child: Image.asset(_png, fit: BoxFit.contain),
      );
    }

    return Semantics(
      label: 'Costruzione della casa',
      image: true,
      child: RawImage(
        image: _fotogrammi[_indiceFotogramma],
        fit: BoxFit.contain,
      ),
    );
  }
}
