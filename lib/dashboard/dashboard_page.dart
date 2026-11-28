import 'package:flutter/material.dart';

import '../principale/in_arrivo.dart';
import '../ui/kit.dart';

/// La Dashboard (spec §7.5, punto 2).
class DashboardPage extends StatelessWidget {
  const DashboardPage({
    super.key,
    required this.nome,
    required this.onImpostazioni,
  });

  final String nome;
  final VoidCallback onImpostazioni;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: paddingScheda(context),
      children: [Saluto(nome: nome, onImpostazioni: onImpostazioni)],
    );
  }
}
