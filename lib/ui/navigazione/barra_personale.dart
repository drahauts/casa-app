import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../base/superficie_vetro.dart';
import '../colori.dart';
import '../tokens.dart';

enum SchedaPersonale { home, profilo }

/// La navigazione principale di Casa. Le destinazioni future mostrano
/// il messaggio senza cambiare la scheda selezionata.
class BarraPersonale extends StatelessWidget {
  const BarraPersonale({
    super.key,
    required this.onHome,
    required this.onProfilo,
    required this.onInArrivo,
    this.attiva = SchedaPersonale.home,
  });

  final VoidCallback onHome;
  final VoidCallback onProfilo;
  final VoidCallback onInArrivo;
  final SchedaPersonale attiva;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    return Padding(
      padding: const EdgeInsets.all(Misure.marginBarra),
      child: Semantics(
        key: const Key('navigazione-personale'),
        container: true,
        role: SemanticsRole.tabBar,
        child: Stack(
          children: [
            Positioned.fill(
              top: Spazi.m,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Raggi.extra),
                child: BackdropFilter(
                  filter: ImageFilter.blur(
                    sigmaX: Misure.sigmaBarra,
                    sigmaY: Misure.sigmaBarra,
                  ),
                  child: SuperficieVetro(
                    raggio: Raggi.extra,
                    sfumatura: c.sfumaturaVetro,
                    bordo: c.primario.withValues(alpha: 0.32),
                    padding: EdgeInsets.zero,
                    child: const SizedBox.expand(),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spazi.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (etichetta, icona) in const [
                    ('Case', Icons.groups_outlined),
                    ('Esplora', Icons.grid_view_rounded),
                    ('Home', Icons.home_rounded),
                    ('Avvisi', Icons.notifications_none_rounded),
                    ('Profilo', Icons.person_outline_rounded),
                  ])
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          top: etichetta == 'Home' ? 0 : Spazi.m,
                          bottom: Spazi.s,
                        ),
                        child: _VocePersonale(
                          etichetta: etichetta,
                          icona: icona,
                          attiva: switch (etichetta) {
                            'Home' => attiva == SchedaPersonale.home,
                            'Profilo' => attiva == SchedaPersonale.profilo,
                            _ => false,
                          },
                          onTap: switch (etichetta) {
                            'Home' => onHome,
                            'Profilo' => onProfilo,
                            _ => onInArrivo,
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VocePersonale extends StatelessWidget {
  const _VocePersonale({
    required this.etichetta,
    required this.icona,
    required this.attiva,
    required this.onTap,
  });

  final String etichetta;
  final IconData icona;
  final bool attiva;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    return Semantics(
      container: true,
      role: SemanticsRole.tab,
      selected: attiva,
      label: etichetta,
      onTap: onTap,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(Raggi.extra),
          gradient: attiva ? c.sfumatura : null,
          boxShadow: attiva
              ? [BoxShadow(color: c.alonePiu, blurRadius: Spazi.l)]
              : null,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(Raggi.extra),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: Misure.areaMinima),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spazi.xs,
                  vertical: Spazi.m,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icona,
                      size: 26,
                      color: attiva ? c.suPrimario : c.testo,
                    ),
                    const SizedBox(height: Spazi.xs),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        etichetta,
                        style: Theme.of(context).textTheme.labelMedium!
                            .copyWith(
                              color: attiva ? c.suPrimario : c.testo,
                              fontWeight: attiva
                                  ? FontWeight.w700
                                  : FontWeight.w500,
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
    );
  }
}
