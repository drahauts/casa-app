import 'package:flutter/material.dart';

import '../ui/tokens.dart';
import 'sceglitore_file.dart';

Future<FonteAllegato?> mostraSceltaFonte(BuildContext context) =>
    showModalBottomSheet<FonteAllegato>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Spazi.l,
            Spazi.s,
            Spazi.l,
            Spazi.l,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Aggiungi un allegato',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: Spazi.s),
              _Voce(
                fonte: FonteAllegato.fotocamera,
                testo: 'Scatta una foto',
                icona: Icons.photo_camera_rounded,
              ),
              _Voce(
                fonte: FonteAllegato.galleria,
                testo: 'Scegli dalla galleria',
                icona: Icons.photo_library_rounded,
              ),
              _Voce(
                fonte: FonteAllegato.pdf,
                testo: 'Scegli un PDF',
                icona: Icons.picture_as_pdf_rounded,
              ),
            ],
          ),
        ),
      ),
    );

class _Voce extends StatelessWidget {
  const _Voce({required this.fonte, required this.testo, required this.icona});
  final FonteAllegato fonte;
  final String testo;
  final IconData icona;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icona),
    title: Text(testo),
    minTileHeight: Misure.areaMinima,
    onTap: () => Navigator.of(context).pop(fonte),
  );
}
