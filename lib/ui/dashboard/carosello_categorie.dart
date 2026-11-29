import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/categoria_spesa.dart';
import '../secondarie/indicatore_passi.dart';
import '../tokens.dart';
import 'griglia_bento.dart';
import 'riquadro_aggiungi.dart';
import 'riquadro_categoria.dart';

/// I riquadri delle categorie in pagine da scorrere in orizzontale: ogni
/// pagina è una griglia 2×2 (2×1 col testo ingrandito, quando la griglia
/// passa a una colonna).
///
/// L'altezza dipende solo dalla prima pagina, non da quante categorie ci
/// sono: le pagine in più si raggiungono con uno swipe. Sotto, i puntini
/// delle pagine (nascosti se la pagina è una sola).
///
/// Con [onAggiungi], se l'ultima pagina non è piena (o non ci sono ancora
/// categorie) il primo posto libero è la card "+" ([RiquadroAggiungi]).
/// Le altre celle vuote restano vuote.
class CaroselloCategorie extends StatefulWidget {
  const CaroselloCategorie({
    super.key,
    required this.categorie,
    required this.onCategoria,
    this.onAggiungi,
  });

  final List<DatiRiquadroCategoria> categorie;
  final ValueChanged<CategoriaSpesa> onCategoria;

  /// Apre una nuova spesa dalla card "+".
  final VoidCallback? onAggiungi;

  @override
  State<CaroselloCategorie> createState() => _CaroselloCategorieState();
}

class _CaroselloCategorieState extends State<CaroselloCategorie> {
  final _controller = PageController();
  var _pagina = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final categorie = widget.categorie;
    final onAggiungi = widget.onAggiungi;
    if (categorie.isEmpty && onAggiungi == null) {
      return const SizedBox.shrink();
    }

    final unaColonna =
        MediaQuery.textScalerOf(context).scale(1) >= Misure.scalaUnaColonna;
    final colonne = unaColonna ? 1 : 2;
    final perPagina = unaColonna
        ? Misure.riquadriPerPaginaUnaColonna
        : Misure.riquadriPerPagina;
    final aspetto = unaColonna
        ? Misure.aspettoRiquadroLargo
        : Misure.aspettoRiquadro;
    final conAggiungi =
        onAggiungi != null &&
        (categorie.isEmpty || categorie.length % perPagina != 0);
    // Le celle: le categorie e, in fondo, l'eventuale card "+".
    final celle = categorie.length + (conAggiungi ? 1 : 0);
    Widget cella(int i) => i < categorie.length
        ? RiquadroCategoria(
            dati: categorie[i],
            aspetto: aspetto,
            onTap: () => widget.onCategoria(categorie[i].categoria),
          )
        : RiquadroAggiungi(onTap: onAggiungi!, aspetto: aspetto);
    final pagine = (celle / perPagina).ceil();
    // Se le categorie diminuiscono, il PageView torna da solo sull'ultima
    // pagina: anche il puntino attivo deve restare valido.
    _pagina = math.min(_pagina, pagine - 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, vincoli) {
            // Altezza della prima pagina: righe × altezza del riquadro.
            final righe = (math.min(celle, perPagina) / colonne).ceil();
            final larghezzaRiquadro =
                (vincoli.maxWidth - Spazi.m * (colonne - 1)) / colonne;
            final altezza =
                righe * (larghezzaRiquadro / aspetto) + (righe - 1) * Spazi.m;
            return SizedBox(
              // Per eccesso: niente overflow da arrotondamenti.
              height: altezza.ceilToDouble(),
              child: PageView.builder(
                controller: _controller,
                itemCount: pagine,
                onPageChanged: (pagina) => setState(() => _pagina = pagina),
                itemBuilder: (context, pagina) => Align(
                  alignment: Alignment.topCenter,
                  child: GrigliaBento(
                    figli: [
                      for (
                        var i = pagina * perPagina;
                        i < math.min(celle, (pagina + 1) * perPagina);
                        i++
                      )
                        cella(i),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        if (pagine > 1) ...[
          const SizedBox(height: Spazi.m),
          Center(
            child: IndicatorePassi(
              totale: pagine,
              attivo: _pagina,
              etichetta: 'Pagina',
            ),
          ),
        ],
      ],
    );
  }
}
