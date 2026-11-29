import 'package:flutter/material.dart';

import '../ui/kit.dart';
import 'filtri_spese.dart';

Future<FiltriSpese?> mostraFiltriSpese(
  BuildContext context,
  FiltriSpese filtri,
) => showModalBottomSheet<FiltriSpese>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _Pannello(filtri: filtri),
);

class _Pannello extends StatefulWidget {
  const _Pannello({required this.filtri});
  final FiltriSpese filtri;
  @override
  State<_Pannello> createState() => _PannelloState();
}

class _PannelloState extends State<_Pannello> {
  late FiltriSpese filtri = widget.filtri.copia();
  late final minimo = TextEditingController(
    text: filtri.minimo == null
        ? ''
        : (filtri.minimo! / 100).toStringAsFixed(2),
  );
  late final massimo = TextEditingController(
    text: filtri.massimo == null
        ? ''
        : (filtri.massimo! / 100).toStringAsFixed(2),
  );
  final form = GlobalKey<FormState>();
  @override
  void dispose() {
    minimo.dispose();
    massimo.dispose();
    super.dispose();
  }

  int? centesimi(String testo) {
    final valore = double.tryParse(testo.trim().replaceAll(',', '.'));
    return valore == null || !valore.isFinite ? null : (valore * 100).round();
  }

  String? valida(String? testo) => testo == null || testo.trim().isEmpty
      ? null
      : centesimi(testo) == null || centesimi(testo)! < 0
      ? 'Inserisci un importo valido'
      : null;
  Future<void> periodo(bool mese) async {
    final oggi = DateTime.now();
    if (mese) {
      final data = await showDatePicker(
        context: context,
        initialDate: filtri.dal ?? oggi,
        firstDate: DateTime(1900),
        lastDate: DateTime(2200),
      );
      if (data != null && mounted) {
        setState(() {
          filtri.dal = DateTime(data.year, data.month);
          filtri.al = DateTime(data.year, data.month + 1, 0);
        });
      }
    } else {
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
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: EdgeInsets.fromLTRB(
      Spazi.l,
      Spazi.l,
      Spazi.l,
      Spazi.l + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Form(
      key: form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Filtri spese', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: Spazi.m),
          Text('Periodo', style: Theme.of(context).textTheme.titleSmall),
          Wrap(
            spacing: Spazi.s,
            children: [
              TextButton(
                onPressed: () => setState(() {
                  filtri.dal = null;
                  filtri.al = null;
                }),
                child: const Text('Tutti i periodi'),
              ),
              TextButton(
                onPressed: () => periodo(true),
                child: const Text('Mese specifico'),
              ),
              TextButton(
                onPressed: () => periodo(false),
                child: const Text('Intervallo'),
              ),
            ],
          ),
          if (filtri.dal != null)
            Text(
              'Dal ${formattaDataBreve(filtri.dal!)} al ${formattaDataBreve(filtri.al!)}',
            ),
          Text('Categoria', style: Theme.of(context).textTheme.titleSmall),
          Wrap(
            spacing: Spazi.s,
            children: [
              FilterChip(
                label: const Text('Tutte le categorie'),
                selected: filtri.categorie.isEmpty,
                onSelected: (_) => setState(() => filtri.categorie = {}),
              ),
              for (final c in CategoriaSpesa.values)
                FilterChip(
                  label: Text(c.etichetta),
                  selected: filtri.categorie.contains(c),
                  onSelected: (scelta) => setState(() {
                    if (scelta) {
                      filtri.categorie.add(c);
                    } else {
                      filtri.categorie.remove(c);
                    }
                  }),
                ),
            ],
          ),
          const SizedBox(height: Spazi.m),
          TextFormField(
            controller: minimo,
            decoration: const InputDecoration(labelText: 'Importo minimo'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: valida,
          ),
          const SizedBox(height: Spazi.s),
          TextFormField(
            controller: massimo,
            decoration: const InputDecoration(labelText: 'Importo massimo'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: (v) {
              final errore = valida(v);
              if (errore != null) return errore;
              if (centesimi(minimo.text) != null &&
                  centesimi(v ?? '') != null &&
                  centesimi(v!)! < centesimi(minimo.text)!) {
                return 'Il massimo deve essere almeno il minimo';
              }
              return null;
            },
          ),
          const SizedBox(height: Spazi.m),
          DropdownButtonFormField<OrdineSpese>(
            initialValue: filtri.ordine,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Ordinamento'),
            items: [
              for (final o in OrdineSpese.values)
                DropdownMenuItem(
                  value: o,
                  child: Text(switch (o) {
                    OrdineSpese.scadenzaCrescente => 'Scadenza crescente',
                    OrdineSpese.scadenzaDecrescente => 'Scadenza decrescente',
                    OrdineSpese.importoCrescente => 'Importo crescente',
                    OrdineSpese.importoDecrescente => 'Importo decrescente',
                  }),
                ),
            ],
            onChanged: (o) => filtri.ordine = o!,
          ),
          const SizedBox(height: Spazi.m),
          FilledButton(
            onPressed: () {
              if (!form.currentState!.validate()) return;
              filtri.minimo = centesimi(minimo.text);
              filtri.massimo = centesimi(massimo.text);
              Navigator.pop(context, filtri);
            },
            child: const Text('Applica filtri'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(
              context,
              FiltriSpese()
                ..testo = filtri.testo
                ..stato = filtri.stato,
            ),
            child: const Text('Reimposta'),
          ),
        ],
      ),
    ),
  );
}
