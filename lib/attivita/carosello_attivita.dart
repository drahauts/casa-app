import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../ui/kit.dart';
import 'attivita.dart';
import 'post_it_attivita.dart';

/// Massimo tre foglietti per pagina. Il viewport cresce con testo e contenuti.
class CaroselloAttivita extends StatefulWidget {
  const CaroselloAttivita({
    super.key,
    required this.attivita,
    required this.oggi,
    required this.onApri,
    required this.onCompleta,
    this.occupato = false,
  });
  final List<Attivita> attivita;
  final DateTime oggi;
  final ValueChanged<Attivita> onApri;
  final ValueChanged<Attivita> onCompleta;
  final bool occupato;
  @override
  State<CaroselloAttivita> createState() => _CaroselloAttivitaState();
}

class _CaroselloAttivitaState extends State<CaroselloAttivita> {
  final _controller = PageController();
  int _pagina = 0;
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lista = widget.attivita;
    final pagine = (lista.length / 3).ceil();
    if (lista.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, vincoli) {
        final altezze = [
          for (final a in lista)
            PostItAttivita.altezza(context, a, widget.oggi, vincoli.maxWidth),
        ];
        double altezza = 0;
        for (var pagina = 0; pagina < pagine; pagina++) {
          final gruppo = altezze.skip(pagina * 3).take(3).toList();
          final somma =
              gruppo.fold(0.0, (totale, h) => totale + h) +
              gruppo.length * Spazi.m;
          altezza = math.max(altezza, somma);
        }
        return Column(
          children: [
            SizedBox(
              height: altezza,
              child: PageView.builder(
                key: const Key('carosello-attivita'),
                controller: _controller,
                itemCount: pagine,
                onPageChanged: (p) => setState(() => _pagina = p),
                itemBuilder: (context, pagina) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (
                      var i = pagina * 3;
                      i < math.min(lista.length, (pagina + 1) * 3);
                      i++
                    )
                      Padding(
                        padding: const EdgeInsets.only(bottom: Spazi.m),
                        child: PostItAttivita(
                          key: ValueKey(lista[i].id),
                          attivita: lista[i],
                          oggi: widget.oggi,
                          indice: i,
                          onApri: () => widget.onApri(lista[i]),
                          onCompleta: widget.occupato
                              ? null
                              : () => widget.onCompleta(lista[i]),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (pagine > 1) ...[
              const SizedBox(height: Spazi.s),
              IndicatorePassi(
                totale: pagine,
                attivo: _pagina,
                etichetta: 'Pagina',
              ),
            ],
          ],
        );
      },
    );
  }
}
