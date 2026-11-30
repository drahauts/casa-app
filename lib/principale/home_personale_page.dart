import 'package:flutter/material.dart';

import '../ui/kit.dart';

/// La Home personale presenta gli ingressi, senza caricare o simulare
/// dati dei moduli futuri. Nome e casa arrivano dal contesto già autenticato.
class HomePersonalePage extends StatelessWidget {
  const HomePersonalePage({
    super.key,
    this.nome,
    this.nomeCasa,
    required this.onWallet,
    required this.onHome,
    required this.onProfilo,
  });

  final String? nome;
  final String? nomeCasa;
  final VoidCallback onWallet;
  final VoidCallback onHome;
  final VoidCallback onProfilo;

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
    void inArrivo() => _inArrivo(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      bottomNavigationBar: SafeArea(
        top: false,
        child: BarraPersonale(
          onHome: onHome,
          onProfilo: onProfilo,
          onInArrivo: inArrivo,
        ),
      ),
      body: Builder(
        builder: (context) => SfondoCasa(
          child: SafeArea(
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
                  SuperficieVetro(
                    key: const Key('casa-attiva'),
                    raggio: Raggi.pillola,
                    sfumatura: c.sfumaturaVetro,
                    bordo: c.primario.withValues(alpha: 0.32),
                    padding: const EdgeInsets.symmetric(
                      horizontal: Spazi.l,
                      vertical: Spazi.m,
                    ),
                    onTap: inArrivo,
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
                              Text(
                                casaDisponibile == null ||
                                        casaDisponibile.isEmpty
                                    ? 'Nessuna casa selezionata'
                                    : casaDisponibile,
                                style: testi.labelMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: Spazi.s),
                        const Icon(Icons.keyboard_arrow_down_rounded),
                      ],
                    ),
                  ),
                  const SizedBox(height: Spazi.m),
                  Semantics(
                    button: true,
                    label: 'Case, Gestisci e cambia casa',
                    onTap: inArrivo,
                    excludeSemantics: true,
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        key: const Key('sezione-case'),
                        onTap: inArrivo,
                        borderRadius: BorderRadius.circular(Raggi.extra),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: Spazi.s,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Stack(
                                alignment: Alignment.bottomCenter,
                                children: [
                                  Container(
                                    width: 200,
                                    height: Spazi.xxl,
                                    decoration: BoxDecoration(
                                      borderRadius: const BorderRadius.all(
                                        Radius.elliptical(100, 16),
                                      ),
                                      gradient: RadialGradient(
                                        colors: [
                                          c.alonePiu.withValues(alpha: 0.3),
                                          c.primario.withValues(alpha: 0.04),
                                        ],
                                      ),
                                      border: Border.all(
                                        color: c.primario.withValues(
                                          alpha: 0.2,
                                        ),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: c.alonePiu.withValues(
                                            alpha: 0.2,
                                          ),
                                          blurRadius: Spazi.xl,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const ImmagineIcona.illustrata(
                                    Immagini.casa,
                                    dimensione:
                                        Misure.illustrazioneCasaPersonale,
                                  ),
                                ],
                              ),
                              const SizedBox(height: Spazi.xs),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text('Case', style: testi.titleLarge),
                                  const SizedBox(width: Spazi.s),
                                  const Icon(Icons.sync_alt_rounded),
                                ],
                              ),
                              const SizedBox(height: Spazi.xs),
                              Text(
                                'Gestisci e cambia casa',
                                style: testi.bodySmall,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: Spazi.l),
                  for (final riga in [
                    [
                      ('Wallet', Immagini.portafoglio),
                      ('Archivio', Immagini.archivio),
                    ],
                    [
                      ('Persone', Immagini.persone),
                      ('Impostazioni', Immagini.impostazioni),
                    ],
                  ]) ...[
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < riga.length; i++) ...[
                            if (i > 0) const SizedBox(width: Spazi.m),
                            Expanded(
                              child: CardFunzione(
                                titolo: riga[i].$1,
                                immagine: riga[i].$2,
                                onTap: riga[i].$1 == 'Wallet'
                                    ? onWallet
                                    : inArrivo,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: Spazi.m),
                  ],
                  const SizedBox(height: Spazi.xs),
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
          ),
        ),
      ),
    );
  }
}
