import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Il campo per un importo in euro (spec §8.5): tastiera numerica con la
/// virgola e "€" a destra. Il valore si legge con `leggiImporto`.
class CampoImporto extends StatelessWidget {
  const CampoImporto({
    super.key,
    required this.controller,
    this.etichetta = 'Importo',
    this.validator,
  });

  final TextEditingController controller;
  final String etichetta;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(labelText: etichetta, suffixText: '€'),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      validator: validator,
    );
  }
}
