import 'package:flutter/material.dart';

import '../ui/kit.dart';

class VisoreFotoPage extends StatelessWidget {
  const VisoreFotoPage({super.key, required this.url, required this.nome});
  final String url;
  final String nome;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    body: SfondoCasa(
      child: SafeArea(
        child: Column(
          children: [
            IntestazioneCasa(
              titolo: nome,
              onIndietro: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: Center(
                child: InteractiveViewer(
                  child: Image.network(url, fit: BoxFit.contain),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
