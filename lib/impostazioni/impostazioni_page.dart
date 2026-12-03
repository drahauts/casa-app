import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../onboarding/onboarding_controller.dart';
import '../onboarding/widgets.dart';
import '../sessione/sessione.dart';
import '../ui/kit.dart';

/// Profilo e impostazioni dell'account (spec §7.5, punto 7).
/// Per ora: profilo, casa con il codice di invito ed "Esci". Face ID,
/// membri e "Rigenera" arriveranno nelle loro fasi.
///
/// Profilo e Casa attiva arrivano dalla sessione; "Esci" dall'onboarding.
class ImpostazioniPage extends ConsumerWidget {
  const ImpostazioniPage({super.key}) : _integrata = false;

  /// Lo stesso Profilo originale, nel contenitore della navigazione personale.
  const ImpostazioniPage.integrata({super.key}) : _integrata = true;

  final bool _integrata;

  Future<void> _copia(BuildContext context, String codice) async {
    await Clipboard.setData(ClipboardData(text: codice));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Codice copiato')));
  }

  Future<void> _esci(
    BuildContext context,
    OnboardingController controller,
  ) async {
    if (controller.occupato) return;
    final conferma = await mostraDialogoConferma(
      context,
      titolo: 'Vuoi uscire dal tuo account?',
      frase: 'Potrai accedere di nuovo quando vuoi.',
      azione: 'Esci',
      illustrazione: Immagini.conferma,
    );
    if (!conferma || !context.mounted || controller.occupato) return;
    await controller.esci();
    if (!context.mounted) return;
    // L'app è tornata al benvenuto: si chiudono le schermate rimaste sopra.
    if (controller.step == OnboardingStep.benvenuto) {
      // Anche i messaggi in basso (per esempio "Spesa pagata · Annulla")
      // appartengono all'account appena uscito.
      ScaffoldMessenger.of(context).clearSnackBars();
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(onboardingControllerProvider);
    final sessione = ref.watch(sessioneCorrenteProvider);
    final fotoUrl = ref.read(sessioneCorrenteProvider.notifier).fotoUrl;
    final contenuto = ListenableBuilder(
      listenable: controller,
      builder: (context, _) =>
          _contenuto(context, controller, sessione, fotoUrl),
    );
    if (_integrata) {
      // Lo Scaffold condiviso include l'altezza della barra in padding.bottom:
      // la SafeArea riserva quello spazio alla navigazione, fuori dalla lista.
      return SafeArea(child: contenuto);
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      bottomNavigationBar: ColoredBox(
        color: CasaColori.of(context).sfondo,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(Spazi.l),
            child: ListenableBuilder(
              listenable: controller,
              builder: (context, _) => _pulsanteEsci(context, controller),
            ),
          ),
        ),
      ),
      body: SfondoCasa(child: SafeArea(child: contenuto)),
    );
  }

  Widget _pulsanteEsci(BuildContext context, OnboardingController controller) =>
      OutlinedButton.icon(
        onPressed: controller.occupato
            ? null
            : () => _esci(context, controller),
        icon: const Icon(Icons.logout_rounded),
        label: const Text('Esci'),
      );

  Widget _contenuto(
    BuildContext context,
    OnboardingController controller,
    Sessione sessione,
    Future<String?> Function(String) fotoUrl,
  ) {
    final testi = Theme.of(context).textTheme;
    final profilo = sessione.profilo;
    final casa = sessione.casaAttiva;
    return ListView(
      padding: const EdgeInsets.all(Spazi.l),
      children: [
        IntestazioneCasa(
          titolo: 'Impostazioni',
          onIndietro: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(height: Spazi.xl),
        Center(
          child: _Avatar(
            nome: profilo?.nome ?? '',
            fotoPath: profilo?.fotoPath,
            fotoUrl: fotoUrl,
          ),
        ),
        const SizedBox(height: Spazi.s),
        Text(
          profilo?.nome ?? '',
          style: testi.headlineSmall,
          textAlign: TextAlign.center,
        ),
        if (casa != null) ...[
          const SizedBox(height: Spazi.xl),
          const IntestazioneSezione(titolo: 'Casa'),
          const SizedBox(height: Spazi.s),
          RigaImpostazione(icona: Icons.home_rounded, testo: casa.nome),
          const SizedBox(height: Spazi.m),
          CardCodiceInvito(
            codice: casa.codiceInvito,
            onCopia: () => _copia(context, casa.codiceInvito),
          ),
          const SizedBox(height: Spazi.s),
          Text(
            'Dai questo codice a chi vuole entrare nella casa.',
            style: testi.bodySmall,
          ),
        ],
        const SizedBox(height: Spazi.xl),
        MessaggioErrore(controller.errore),
        if (_integrata) _pulsanteEsci(context, controller),
      ],
    );
  }
}

/// La foto del profilo (dall'URL firmato), oppure l'iniziale del nome.
class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.nome,
    required this.fotoPath,
    required this.fotoUrl,
  });

  final String nome;
  final String? fotoPath;
  final Future<String?> Function(String) fotoUrl;

  @override
  Widget build(BuildContext context) {
    final senzaFoto = AvatarCasa(nome: nome, dimensione: Misure.avatarGrande);
    final path = fotoPath;
    if (path == null) return senzaFoto;
    return FutureBuilder<String?>(
      future: fotoUrl(path).catchError((_) => null),
      builder: (context, snapshot) {
        final url = snapshot.data;
        if (url == null) return senzaFoto;
        return AvatarCasa(
          nome: nome,
          foto: NetworkImage(url),
          dimensione: Misure.avatarGrande,
        );
      },
    );
  }
}
