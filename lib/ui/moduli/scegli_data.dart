import 'package:flutter/material.dart';

/// Apre il calendario per scegliere una data (spec §8.5). La lingua (italiano)
/// e i colori vengono dall'app e dal tema del kit.
Future<DateTime?> scegliData(
  BuildContext context, {
  required DateTime iniziale,
}) {
  return showDatePicker(
    context: context,
    initialDate: iniziale,
    firstDate: DateTime(2000),
    lastDate: DateTime(2100),
  );
}
