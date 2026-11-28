import 'package:flutter/material.dart';

import '../ui/kit.dart';

/// Il segnaposto delle schede che arriveranno nella Fase 4 (Attività e
/// Storico): il titolo della scheda e "In arrivo".
class InArrivo extends StatelessWidget {
  const InArrivo({super.key, required this.scheda});

  final SchedaCasa scheda;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: paddingScheda(context),
      children: [
        Text(
          scheda.etichetta,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        StatoVuoto(icona: scheda.icona, frase: 'In arrivo'),
      ],
    );
  }
}

/// Il margine delle schede principali: in basso lascia lo spazio della
/// barra, che galleggia sopra il contenuto (lo `Scaffold` con `extendBody`
/// mette la sua altezza in `MediaQuery.padding.bottom`).
EdgeInsets paddingScheda(BuildContext context) => EdgeInsets.fromLTRB(
  Spazi.l,
  Spazi.l,
  Spazi.l,
  Spazi.l + MediaQuery.paddingOf(context).bottom,
);
