import 'package:flutter/material.dart';

import '../ui/kit.dart';
import 'attivita.dart';
import 'filtri_attivita.dart';

Future<FiltriAttivita?> mostraFiltriAttivita(
  BuildContext context,
  FiltriAttivita filtri,
) => showModalBottomSheet<FiltriAttivita>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _Pannello(filtri: filtri),
);

class _Pannello extends StatefulWidget {
  const _Pannello({required this.filtri});
  final FiltriAttivita filtri;
  @override
  State<_Pannello> createState() => _PannelloState();
}

class _PannelloState extends State<_Pannello> {
  late FiltriAttivita filtri = widget.filtri.copia();
  Future<void> _periodo() async {
    final date = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(2200),
      initialDateRange: filtri.dal != null && filtri.al != null
          ? DateTimeRange(start: filtri.dal!, end: filtri.al!)
          : null,
    );
    if (date != null && mounted) {
      setState(() {
        filtri.dal = date.start;
        filtri.al = date.end;
      });
    }
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      Spazi.l,
      Spazi.l,
      Spazi.l,
      Spazi.l + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Filtri attività', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: Spazi.m),
        Text('Scadenza', style: Theme.of(context).textTheme.titleSmall),
        Wrap(
          spacing: Spazi.s,
          children: [
            TextButton(
              onPressed: () => setState(() {
                filtri.dal = null;
                filtri.al = null;
              }),
              child: const Text('Tutte le date'),
            ),
            TextButton(
              onPressed: _periodo,
              child: const Text('Scegli intervallo'),
            ),
          ],
        ),
        if (filtri.dal != null)
          Text(
            'Dal ${formattaDataLunga(filtri.dal!)} al ${formattaDataLunga(filtri.al!)}',
          ),
        const SizedBox(height: Spazi.m),
        DropdownButtonFormField<PrioritaAttivita>(
          initialValue: filtri.priorita,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Priorità'),
          items: [
            const DropdownMenuItem(
              value: null,
              child: Text('Tutte le priorità'),
            ),
            for (final p in PrioritaAttivita.values)
              DropdownMenuItem(value: p, child: Text(p.etichetta)),
          ],
          onChanged: (p) => filtri.priorita = p,
        ),
        const SizedBox(height: Spazi.m),
        DropdownButtonFormField<OrdineAttivita>(
          initialValue: filtri.ordine,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Ordinamento'),
          items: [
            for (final o in OrdineAttivita.values)
              DropdownMenuItem(value: o, child: Text(o.etichetta)),
          ],
          onChanged: (o) => filtri.ordine = o!,
        ),
        const SizedBox(height: Spazi.l),
        FilledButton(
          onPressed: () => Navigator.pop(context, filtri),
          child: const Text('Applica filtri'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(
            context,
            FiltriAttivita()
              ..testo = filtri.testo
              ..periodo = filtri.periodo,
          ),
          child: const Text('Reimposta'),
        ),
      ],
    ),
  );
}
