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

  static TextStyle titoloStyle(BuildContext context) => Theme.of(context)
      .textTheme
      .titleMedium!
      .copyWith(
        color: CasaColori.chiaro.testo,
        height: 1.25,
        fontWeight: FontWeight.w700,
      );
  static TextStyle dettaglioStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodySmall!
          .copyWith(color: CasaColori.chiaro.testoSecondario, height: 1.35);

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
          Spazi.l -
          Spazi.xs,
    );
    double misura(String testo, TextStyle stile) {
      final painter = TextPainter(
        text: TextSpan(text: testo, style: stile),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
      )..layout(maxWidth: disponibile);
      final altezza = painter.height;
      painter.dispose();
      return altezza;
    }

    return (math.max(
              Misure.areaMinima,
              misura(a.titolo, titoloStyle(context)) +
                  Spazi.xs +
                  misura(dettaglio(a, oggi), dettaglioStyle(context)),
            ) +
            Spazi.l * 2)
        .ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    const colori = [
      CategoriaSpesa.condominio,
      CategoriaSpesa.luce,
      CategoriaSpesa.altro,
      CategoriaSpesa.acqua,
    ];
    final accento = indice % colori.length == 2
        ? c.primarioPieno
        : c.categorie[colori[indice % colori.length]]!.sfondo.colors.first;
    final carta = Color.lerp(
      CasaColori.chiaro.sfondo,
      accento.withValues(alpha: 1),
      0.18,
    )!;
    final ritardo =
        !attivita.fatta &&
        attivita.scadenza != null &&
        giorniAllaScadenza(attivita.scadenza!, oggi) < 0;
    final stileDettaglio = dettaglioStyle(context)
        .copyWith(color: ritardo ? CasaColori.chiaro.erroreTesto : null);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Raggi.extra),
        boxShadow: [
          BoxShadow(
            color: c.ombra,
            blurRadius: Spazi.m,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: carta,
        borderRadius: BorderRadius.circular(Raggi.extra),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onApri,
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Spazi.m,
                  vertical: Spazi.l,
                ),
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: Misure.areaMinima,
                      child: Checkbox(
                        key: const Key('casella-attivita'),
                        value: attivita.fatta,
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
                          Text(attivita.titolo, style: titoloStyle(context)),
                          const SizedBox(height: Spazi.xs),
                          Text(
                            dettaglio(attivita, oggi),
                            style: stileDettaglio,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: Spazi.xs),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: Spazi.l,
                      color: c.primarioPieno,
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 2,
                right: Spazi.xl,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: Icon(
                      Icons.push_pin_rounded,
                      size: Spazi.l,
                      color: accento.withValues(alpha: 1),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: -Spazi.s,
                right: -Spazi.s,
                child: IgnorePointer(
                  child: Transform.rotate(
                    angle: math.pi / 4,
                    child: SizedBox.square(
                      dimension: Spazi.xl,
                      child: ColoredBox(
                        color: Color.lerp(carta, accento, 0.25)!,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
