import 'package:flutter/material.dart';

/// Il titolo di una sezione ("In scadenza", "Da fare") con un'azione
/// facoltativa a destra ("Vedi tutte ›", "2 ›") (spec §8.2).
class IntestazioneSezione extends StatelessWidget {
  const IntestazioneSezione({
    super.key,
    required this.titolo,
    this.azione,
    this.onAzione,
  });

  final String titolo;
  final String? azione;
  final VoidCallback? onAzione;

  @override
  Widget build(BuildContext context) {
    final azione = this.azione;
    return Row(
      children: [
        Expanded(
          child: Text(titolo, style: Theme.of(context).textTheme.titleMedium),
        ),
        if (azione != null)
          TextButton.icon(
            onPressed: onAzione,
            iconAlignment: IconAlignment.end,
            icon: const Icon(Icons.chevron_right_rounded, size: 18),
            label: Text(azione),
          ),
      ],
    );
  }
}
