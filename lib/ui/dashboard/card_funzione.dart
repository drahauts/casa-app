import 'package:flutter/material.dart';

import '../colori.dart';
import '../immagini.dart';
import '../tokens.dart';
import '../base/superficie_vetro.dart';

/// Un ingresso illustrato nella Home personale. Le quattro funzioni
/// condividono proporzioni, feedback Material e una sola etichetta accessibile.
class CardFunzione extends StatefulWidget {
  const CardFunzione({
    super.key,
    required this.titolo,
    required this.immagine,
    required this.onTap,
    this.feedbackTocco = false,
  });

  final String titolo;
  final String immagine;
  final VoidCallback onTap;
  final bool feedbackTocco;

  @override
  State<CardFunzione> createState() => _CardFunzioneState();
}

class _CardFunzioneState extends State<CardFunzione> {
  bool _compressa = false;

  void _comprimi() {
    if (!widget.feedbackTocco || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    if (!_compressa) setState(() => _compressa = true);
  }

  void _rilascia() {
    if (_compressa) setState(() => _compressa = false);
  }

  void _tocca() {
    _comprimi();
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final contenuto = Semantics(
      button: true,
      label: widget.titolo,
      onTap: _tocca,
      excludeSemantics: true,
      child: SuperficieVetro(
        raggio: Raggi.extra,
        sfumatura: c.sfumaturaVetro,
        bordo: c.primario.withValues(alpha: 0.32),
        padding: const EdgeInsets.all(Spazi.s),
        onTap: _tocca,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: Misure.altezzaIllustrazioneFunzione,
              child: Center(
                child: ImmagineIcona.illustrata(
                  widget.immagine,
                  dimensione: Misure.illustrazioneFunzione,
                ),
              ),
            ),
            const SizedBox(height: Spazi.xs),
            Text(
              widget.titolo,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
    if (!widget.feedbackTocco) return contenuto;
    final ridotto = MediaQuery.disableAnimationsOf(context);
    return Listener(
      onPointerDown: (_) => _comprimi(),
      onPointerCancel: (_) => _rilascia(),
      child: AnimatedScale(
        scale: _compressa && !ridotto ? 0.97 : 1,
        duration: ridotto ? Duration.zero : const Duration(milliseconds: 90),
        curve: Curves.easeOutCubic,
        onEnd: _rilascia,
        child: contenuto,
      ),
    );
  }
}
