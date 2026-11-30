import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../colori.dart';
import '../immagini.dart';
import '../tokens.dart';
import 'pulsanti.dart';

/// Quando una lista è vuota: icona grande, una frase e un pulsante
/// facoltativo (spec §8.6).
class StatoVuoto extends StatelessWidget {
  const StatoVuoto({
    super.key,
    required IconData this.icona,
    required String this.frase,
    this.azione,
    this.onAzione,
  }) : immagine = null;

  /// Variante a tutta pagina: solo illustrazione e azione, nella SafeArea.
  const StatoVuoto.illustrato({
    super.key,
    required String this.immagine,
    required String this.azione,
    required VoidCallback this.onAzione,
  }) : icona = null,
       frase = null;

  final IconData? icona;
  final String? frase;
  final String? immagine;
  final String? azione;
  final VoidCallback? onAzione;

  @override
  Widget build(BuildContext context) {
    final azione = this.azione;
    if (immagine case final percorso?) {
      return SafeArea(
        child: LayoutBuilder(
          builder: (context, vincoli) {
            final dimensione = math.min(
              Misure.illustrazioneStatoVuoto,
              math.min(vincoli.maxWidth * 0.55, vincoli.maxHeight * 0.42),
            );
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: vincoli.maxHeight,
                  minWidth: vincoli.maxWidth,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(Spazi.l),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ImmagineIcona.illustrata(
                        percorso,
                        dimensione: dimensione,
                      ),
                      const SizedBox(height: Spazi.xl),
                      SizedBox(
                        width: Misure.larghezzaAzioneStatoVuoto,
                        child: PulsantePrimario.illustrato(
                          testo: azione!,
                          icona: const ImmagineIcona(
                            Immagini.aggiungi,
                            dimensione: Spazi.xxl,
                          ),
                          onPressed: onAzione!,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    }
    final c = CasaColori.of(context);
    return Padding(
      padding: const EdgeInsets.all(Spazi.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icona, size: 48, color: c.testoSecondario),
          const SizedBox(height: Spazi.m),
          Text(
            frase!,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (azione != null) ...[
            const SizedBox(height: Spazi.l),
            FilledButton(onPressed: onAzione, child: Text(azione)),
          ],
        ],
      ),
    );
  }
}

/// Un riquadro "fantasma" fermo, della forma del componente che sta
/// caricando (spec §8.6). Niente animazione: costa poco e non distrae.
class Scheletro extends StatelessWidget {
  const Scheletro({
    super.key,
    this.larghezza,
    required this.altezza,
    this.raggio = Raggi.medio,
  });

  final double? larghezza;
  final double altezza;
  final double raggio;

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    return ExcludeSemantics(
      child: Container(
        width: larghezza,
        height: altezza,
        decoration: BoxDecoration(
          color: c.vetro,
          borderRadius: BorderRadius.circular(raggio),
          border: Border.all(color: c.vetroBordo),
        ),
      ),
    );
  }
}

/// La striscia in alto quando manca la rete (spec principale §3).
class BannerConnessione extends StatelessWidget {
  const BannerConnessione({super.key});

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    return Semantics(
      liveRegion: true,
      child: ColoredBox(
        color: c.errore,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Spazi.l,
            vertical: Spazi.s,
          ),
          child: Row(
            children: [
              Icon(Icons.wifi_off_rounded, size: 18, color: c.suPrimario),
              const SizedBox(width: Spazi.s),
              Expanded(
                child: Text(
                  'Nessuna connessione',
                  style: Theme.of(context).textTheme.labelMedium!
                      .copyWith(color: c.suPrimario),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
