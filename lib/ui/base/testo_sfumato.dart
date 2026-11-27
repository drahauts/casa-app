import 'package:flutter/material.dart';

/// Un testo colorato con una sfumatura: il totale e la parola "Casa" del
/// benvenuto (spec §7.1, `sfumaturaTotale`).
class TestoSfumato extends StatelessWidget {
  const TestoSfumato(
    this.testo, {
    super.key,
    required this.stile,
    required this.sfumatura,
  });

  final String testo;
  final TextStyle stile;
  final Gradient sfumatura;

  @override
  Widget build(BuildContext context) {
    // Lo ShaderMask "colora" con la sfumatura quello che c'è sotto:
    // il testo va disegnato in bianco pieno.
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: sfumatura.createShader,
      child: Text(testo, style: stile.copyWith(color: Colors.white)),
    );
  }
}
