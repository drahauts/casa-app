import 'package:flutter/material.dart';

import '../../ui/kit.dart';
import 'orbita_moduli.dart';

/// La Home personale: la Casa attiva al centro dei moduli condivisi e, fuori
/// dall'orbita, lo spazio personale (Diario). Non carica né simula dati dei
/// moduli futuri. Nome e casa arrivano dal contesto già autenticato.
class HomePersonalePage extends StatelessWidget {
  const HomePersonalePage({
    super.key,
    this.nome,
    this.nomeCasa,
    required this.onWallet,
    required this.onAttivita,
  });

  final String? nome;
  final String? nomeCasa;
  final VoidCallback onWallet;

  /// Ponte temporaneo: apre il Wallet sulla scheda Attività, finché Attività
  /// non diventa un modulo a sé (spec 2026-12-03-home-orbita).
  final VoidCallback onAttivita;

  void _inArrivo(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Funzionalità in arrivo')));
  }

  @override
  Widget build(BuildContext context) {
    final c = CasaColori.of(context);
    final testi = Theme.of(context).textTheme;
    final nomeDisponibile = nome?.trim();
    final casaDisponibile = nomeCasa?.trim();
    final nomeCasaMostrato = casaDisponibile == null || casaDisponibile.isEmpty
        ? 'Nessuna casa selezionata'
        : casaDisponibile;
    void inArrivo() => _inArrivo(context);
    return SafeArea(
      bottom: false,
      child: SingleChildScrollView(
        key: const PageStorageKey('home-personale'),
        padding: EdgeInsets.fromLTRB(
          Spazi.xl,
          Spazi.l,
          Spazi.xl,
          Spazi.xl + MediaQuery.paddingOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Saluto(
              nome: nomeDisponibile == null || nomeDisponibile.isEmpty
                  ? 'Ciao'
                  : nomeDisponibile,
              azione: PulsanteCerchio(
                icona: Icons.notifications_none_rounded,
                etichetta: 'Notifiche',
                onPressed: inArrivo,
              ),
            ),
            const SizedBox(height: Spazi.l),
            // Solo informativo finché non esiste la scelta delle Case.
            SuperficieVetro(
              key: const Key('casa-attiva'),
              raggio: Raggi.pillola,
              sfumatura: c.sfumaturaVetro,
              bordo: c.primario.withValues(alpha: 0.32),
              padding: const EdgeInsets.symmetric(
                horizontal: Spazi.l,
                vertical: Spazi.m,
              ),
              child: Row(
                children: [
                  Icon(Icons.home_rounded, color: c.primario),
                  const SizedBox(width: Spazi.m),
                  Expanded(
                    child: Wrap(
                      spacing: Spazi.xs,
                      children: [
                        Text(
                          'Casa attiva:',
                          style: testi.bodySmall!.copyWith(
                            color: c.testoSecondario,
                          ),
                        ),
                        Text(nomeCasaMostrato, style: testi.labelMedium),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: Spazi.xl),
            OrbitaModuli(
              nomeCasa: nomeCasaMostrato,
              moduli: [
                ModuloOrbita(
                  titolo: 'Wallet',
                  immagine: Immagini.portafoglio,
                  onTap: onWallet,
                  feedbackTocco: true,
                ),
                ModuloOrbita(
                  titolo: 'Attività',
                  immagine: Immagini.calendario,
                  onTap: onAttivita,
                  feedbackTocco: true,
                ),
                ModuloOrbita(
                  titolo: 'Persone',
                  immagine: Immagini.persone,
                  onTap: inArrivo,
                ),
                ModuloOrbita(
                  titolo: 'Impostazioni',
                  immagine: Immagini.impostazioni,
                  onTap: inArrivo,
                ),
                ModuloOrbita(
                  titolo: 'Archivio',
                  immagine: Immagini.archivio,
                  onTap: inArrivo,
                ),
              ],
            ),
            const SizedBox(height: Spazi.xl),
            Semantics(
              button: true,
              label: 'Il mio diario, Spazio personale, solo per te',
              onTap: inArrivo,
              excludeSemantics: true,
              child: SuperficieVetro(
                raggio: Raggi.extra,
                sfumatura: c.sfumaturaVetro,
                bordo: c.primario.withValues(alpha: 0.32),
                onTap: inArrivo,
                child: Row(
                  children: [
                    const ImmagineIcona(
                      Immagini.diario,
                      dimensione: Misure.illustrazioneDiario,
                    ),
                    const SizedBox(width: Spazi.l),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Il mio diario', style: testi.titleLarge),
                          const SizedBox(height: Spazi.s),
                          Text.rich(
                            TextSpan(
                              children: [
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.middle,
                                  child: Icon(
                                    Icons.lock_outline_rounded,
                                    size: Spazi.l,
                                    color: c.primario,
                                  ),
                                ),
                                const TextSpan(
                                  text: ' Spazio personale, solo per te',
                                ),
                              ],
                            ),
                            style: testi.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: Spazi.s),
                    Icon(Icons.chevron_right_rounded, color: c.primario),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
