import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../colori.dart';
import '../tokens.dart';

/// Le 4 schede principali dell'app (spec §7.7, §8.4).
enum SchedaCasa {
  home('Home', Icons.home_rounded),
  spese('Spese', Icons.euro_rounded),
  attivita('Attività', Icons.task_alt_rounded),
  storico('Storico', Icons.history_rounded);

  const SchedaCasa(this.etichetta, this.icona);

  final String etichetta;
  final IconData icona;
}

/// La barra di navigazione che galleggia in basso, con il + al centro
/// (spec §8.4). È fatta a mano perché `NavigationBar` non permette il +
/// in mezzo; per lo screen reader le voci sono comunque "schede".
///
/// È l'unico componente del kit con la sfocatura vera (spec §7.6).
class BarraCasa extends StatelessWidget {
  const BarraCasa({
    super.key,
    required this.attiva,
    required this.onCambia,
    required this.onPiu,
  });

  final SchedaCasa attiva;
  final ValueChanged<SchedaCasa> onCambia;
  final VoidCallback onPiu;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final angoli = BorderRadius.circular(Raggi.extra);
    Widget voce(SchedaCasa s) => Expanded(
      child: _Voce(scheda: s, attiva: s == attiva, onTap: () => onCambia(s)),
    );
    final barra = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: angoli,
        boxShadow: [
          BoxShadow(color: c.ombra, blurRadius: 24, offset: const Offset(0, 8)),
        ],
      ),
      child: ClipRRect(
        borderRadius: angoli,
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: Misure.sigmaBarra,
            sigmaY: Misure.sigmaBarra,
          ),
          child: Container(
            constraints: const BoxConstraints(minHeight: Misure.altezzaBarra),
            decoration: BoxDecoration(
              color: c.vetro,
              borderRadius: angoli,
              border: Border.all(color: c.vetroBordo),
            ),
            padding: const EdgeInsets.symmetric(horizontal: Spazi.xs),
            // Per lo screen reader è una barra di schede ("scheda 2 di 4").
            child: Semantics(
              container: true,
              role: SemanticsRole.tabBar,
              child: Row(
                children: [
                  voce(SchedaCasa.home),
                  voce(SchedaCasa.spese),
                  // Lo spazio sotto il +.
                  const SizedBox(width: Misure.pulsantePiu + Spazi.s),
                  voce(SchedaCasa.attivita),
                  voce(SchedaCasa.storico),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.all(Misure.marginBarra),
      // Il + è rialzato di metà della sua altezza: lo Stack include anche
      // quella metà, altrimenti la parte sopra la barra non riceverebbe i tocchi.
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: Misure.pulsantePiu / 2),
            child: barra,
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Center(child: PulsantePiu(onPressed: onPiu)),
          ),
        ],
      ),
    );
  }
}

class _Voce extends StatelessWidget {
  const _Voce({
    required this.scheda,
    required this.attiva,
    required this.onTap,
  });

  final SchedaCasa scheda;
  final bool attiva;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final colore = attiva ? c.testo : c.testoSecondario;
    final durata = Movimento.durata(context, Movimento.breve);
    return Semantics(
      container: true,
      role: SemanticsRole.tab,
      selected: attiva,
      label: scheda.etichetta,
      onTap: onTap,
      excludeSemantics: true,
      child: InkResponse(
        key: ValueKey(scheda),
        onTap: onTap,
        containedInkWell: true,
        highlightShape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(Raggi.medio),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: Misure.areaMinima),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: Spazi.s),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(scheda.icona, color: colore, size: 22),
                const SizedBox(height: Spazi.xs / 2),
                // Su una riga sola: se il testo è grande, si rimpicciolisce.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    scheda.etichetta,
                    maxLines: 1,
                    style: Theme.of(context).textTheme.labelSmall!.copyWith(
                      color: colore,
                      fontWeight: attiva ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
                const SizedBox(height: Spazi.xs),
                AnimatedContainer(
                  duration: durata,
                  curve: Movimento.curva,
                  width: Misure.trattinoLarghezza,
                  height: Misure.trattinoAltezza,
                  decoration: BoxDecoration(
                    color: attiva
                        ? c.primario
                        : c.primario.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(Raggi.pillola),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Il + rotondo in sfumatura al centro della barra (spec §8.4).
class PulsantePiu extends StatelessWidget {
  const PulsantePiu({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    return Tooltip(
      message: 'Aggiungi',
      child: Semantics(
        button: true,
        child: Container(
          key: const Key('cerchio-piu'),
          width: Misure.pulsantePiu,
          height: Misure.pulsantePiu,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: c.sfumatura,
            boxShadow: [BoxShadow(color: c.alonePiu, blurRadius: 24)],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onPressed,
              child: Icon(Icons.add_rounded, color: c.suPrimario, size: 28),
            ),
          ),
        ),
      ),
    );
  }
}
