import 'package:flutter/material.dart';

import '../colori.dart';
import '../tokens.dart';

/// La foto rotonda di una persona. Se manca (o non si carica), l'iniziale del
/// nome in bianco sulla `sfumatura` (spec §8.6).
class AvatarCasa extends StatelessWidget {
  const AvatarCasa({
    super.key,
    required this.nome,
    this.foto,
    this.dimensione = Misure.avatarPiccolo,
  });

  final String nome;
  final ImageProvider? foto;

  /// 36 nelle liste, 72 nelle Impostazioni e nell'onboarding.
  final double dimensione;

  String get _iniziale {
    final pulito = nome.trim();
    return pulito.isEmpty ? '?' : pulito.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final iniziale = Center(
      child: Text(
        _iniziale,
        style: TextStyle(
          color: c.suPrimario,
          fontSize: dimensione * 0.42,
          fontWeight: FontWeight.w800,
        ),
        // L'iniziale deve stare nel cerchio anche con il testo ingrandito.
        textScaler: TextScaler.noScaling,
      ),
    );
    final foto = this.foto;
    return Semantics(
      label: 'Foto di $nome',
      image: true,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: dimensione,
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: c.sfumatura,
            ),
            child: foto == null
                ? iniziale
                : ClipOval(
                    child: Image(
                      image: foto,
                      width: dimensione,
                      height: dimensione,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => iniziale,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
