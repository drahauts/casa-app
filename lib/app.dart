import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:image_picker/image_picker.dart';

import 'onboarding/account_screen.dart';
import 'onboarding/home_choice_screen.dart';
import 'onboarding/name_screen.dart';
import 'onboarding/onboarding_controller.dart';
import 'onboarding/photo_screen.dart';
import 'onboarding/recupero_password_screen.dart';
import 'onboarding/welcome_screen.dart';
import 'onboarding/widgets.dart';
import 'avvio/splash_casa.dart';
import 'avvio/precaricamento_casa.dart';
import 'principale/schermata_principale.dart';
import 'principale/schermata_casa.dart';
import 'impostazioni/impostazioni_page.dart';
import 'allegati/allegati_repository.dart';
import 'attivita/attivita_repository.dart';
import 'spese/spese_repository.dart';
import 'ui/kit.dart';

class CasaStartupData {
  const CasaStartupData({
    required this.supabaseConfigured,
    this.controller,
    this.spese,
    this.attivita,
    this.allegati,
    this.datiCasaPrecaricati,
    this.adesso = DateTime.now,
  });

  final bool supabaseConfigured;
  final OnboardingController? controller;
  final SpeseRepository? spese;
  final AttivitaRepository? attivita;
  final AllegatiRepository Function(String homeId)? allegati;
  final DatiCasaPrecaricati? datiCasaPrecaricati;
  final DateTime Function() adesso;
}

class CasaApp extends StatelessWidget {
  const CasaApp({
    super.key,
    required this.supabaseConfigured,
    this.controller,
    this.spese,
    this.attivita,
    this.allegati,
    this.datiCasaPrecaricati,
    this.adesso = DateTime.now,
    this.carica,
  });

  const CasaApp.avvio({super.key, required this.carica})
    : supabaseConfigured = false,
      controller = null,
      spese = null,
      attivita = null,
      allegati = null,
      datiCasaPrecaricati = null,
      adesso = DateTime.now;

  final bool supabaseConfigured;

  /// Null quando Supabase non è configurato (non c'è niente da collegare).
  final OnboardingController? controller;

  /// Le spese della casa: serve dopo l'onboarding (passo `completato`).
  final SpeseRepository? spese;

  /// Le attività della casa (come [spese]).
  final AttivitaRepository? attivita;

  /// Gli allegati: si creano quando si conosce la casa (servono i percorsi
  /// `<id della casa>/…` del bucket).
  final AllegatiRepository Function(String homeId)? allegati;
  final DatiCasaPrecaricati? datiCasaPrecaricati;

  /// L'orologio: nei test si usa una data fissa.
  final DateTime Function() adesso;
  final Future<CasaStartupData> Function()? carica;

  @override
  Widget build(BuildContext context) {
    final controller = this.controller;
    return MaterialApp(
      title: 'Casa',
      theme: temaChiaro,
      darkTheme: temaScuro,
      themeMode: ThemeMode.system,
      locale: const Locale('it', 'IT'),
      supportedLocales: const [Locale('it', 'IT')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => CorniceCasa(child: child!),
      home: carica == null
          ? _CasaContenuto(
              dati: CasaStartupData(
                supabaseConfigured: supabaseConfigured,
                controller: controller,
                spese: spese,
                attivita: attivita,
                allegati: allegati,
                datiCasaPrecaricati: datiCasaPrecaricati,
                adesso: adesso,
              ),
            )
          : _CasaAvvio(carica: carica!),
    );
  }
}

class _CasaContenuto extends StatelessWidget {
  const _CasaContenuto({required this.dati});

  final CasaStartupData dati;

  @override
  Widget build(BuildContext context) {
    final controller = dati.controller;
    if (!dati.supabaseConfigured || controller == null) {
      return _StatoConfigurazione(supabaseConfigured: dati.supabaseConfigured);
    }
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => _schermata(controller, dati),
    );
  }
}

Widget _schermata(OnboardingController controller, CasaStartupData dati) {
  final precaricati = dati.datiCasaPrecaricati;
  final casaId = controller.casa?.id;
  final precaricatiDellaCasa =
      precaricati?.homeId == casaId &&
          precaricati?.sessione == controller.sessione
      ? precaricati
      : null;
  return switch (controller.step) {
    OnboardingStep.caricamento => _Caricamento(controller: controller),
    OnboardingStep.benvenuto => WelcomeScreen(
      onAccedi: controller.vaiAdAccount,
    ),
    OnboardingStep.account => AccountScreen.accesso(
      key: const ValueKey(OnboardingStep.account),
      controller: controller,
    ),
    OnboardingStep.registrazione => AccountScreen.registrazione(
      key: const ValueKey(OnboardingStep.registrazione),
      controller: controller,
    ),
    OnboardingStep.recupero => RecuperoPasswordScreen(
      key: const ValueKey(OnboardingStep.recupero),
      controller: controller,
      nuovaPassword: false,
    ),
    OnboardingStep.nuovaPassword => RecuperoPasswordScreen(
      key: const ValueKey(OnboardingStep.nuovaPassword),
      controller: controller,
      nuovaPassword: true,
    ),
    OnboardingStep.nome => NameScreen(controller: controller),
    OnboardingStep.foto => PhotoScreen(
      controller: controller,
      scegliFoto: () => ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 512,
        imageQuality: 80,
      ),
    ),
    OnboardingStep.casa => HomeChoiceScreen(controller: controller),
    // La chiave cambia con la casa: dopo "Esci" e un altro accesso si
    // crea un nuovo controller delle spese, senza quelle della casa di prima.
    OnboardingStep.completato => SchermataCasa(
      key: ValueKey('${controller.sessione}:${controller.casa?.id}'),
      nome: controller.profilo?.nome,
      nomeCasa: controller.casa?.nome,
      profiloBuilder: (navigazione) => ImpostazioniPage(
        controller: controller,
        titolo: 'Profilo',
        navigazione: navigazione,
      ),
      walletBuilder: (onHome) => SchermataPrincipale(
        onboarding: controller,
        repository: dati.spese!,
        attivita: dati.attivita!,
        allegati: dati.allegati!(controller.casa!.id),
        spesePrecaricate: precaricatiDellaCasa?.spese,
        attivitaPrecaricate: precaricatiDellaCasa?.attivita,
        adesso: dati.adesso,
        onHome: onHome,
      ),
    ),
  };
}

class _CasaAvvio extends StatefulWidget {
  const _CasaAvvio({required this.carica});

  final Future<CasaStartupData> Function() carica;

  @override
  State<_CasaAvvio> createState() => _CasaAvvioState();
}

class _CasaAvvioState extends State<_CasaAvvio> {
  late Future<CasaStartupData> _caricamento;
  var _animazioneCompletata = false;
  String? _avatarInPrecaricamento;
  String? _avatarPrecaricato;

  @override
  void initState() {
    super.initState();
    _caricamento = widget.carica();
  }

  void _riprova() {
    _avatarInPrecaricamento = null;
    _avatarPrecaricato = null;
    setState(() => _caricamento = widget.carica());
  }

  void _avviaPrecaricamentoAvatar(BuildContext context, CasaStartupData dati) {
    final controller = dati.controller;
    final percorso = controller?.profilo?.fotoPath;
    if (controller == null ||
        percorso == null ||
        percorso == _avatarInPrecaricamento) {
      return;
    }
    _avatarInPrecaricamento = percorso;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_precaricaAvatar(context, controller, percorso));
    });
  }

  Future<void> _precaricaAvatar(
    BuildContext context,
    OnboardingController controller,
    String percorso,
  ) async {
    try {
      final url = await controller.fotoUrl(percorso);
      if (url == null || !context.mounted) return;
      await precacheImage(
        NetworkImage(url),
        context,
      ).timeout(const Duration(seconds: 4));
    } catch (_) {
      // L'avatar è facoltativo: la Home resta disponibile anche senza rete.
    } finally {
      if (mounted && _avatarInPrecaricamento == percorso) {
        setState(() => _avatarPrecaricato = percorso);
      }
    }
  }

  void _animazioneFinita() {
    if (!mounted || _animazioneCompletata) return;
    setState(() => _animazioneCompletata = true);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<CasaStartupData>(
      future: _caricamento,
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          _avviaPrecaricamentoAvatar(context, snapshot.data!);
        }
        final percorsoAvatar = snapshot.data?.controller?.profilo?.fotoPath;
        final avatarPronto =
            percorsoAvatar == null || percorsoAvatar == _avatarPrecaricato;
        if (snapshot.hasData && _animazioneCompletata && avatarPronto) {
          return _CasaContenuto(dati: snapshot.data!);
        }
        if (snapshot.hasError && _animazioneCompletata) {
          return _ErroreAvvio(onRiprova: _riprova);
        }
        return SplashCasa(
          animazioneGiaCompletata: _animazioneCompletata,
          caricamentoInCorso:
              (!snapshot.hasData && !snapshot.hasError) || !avatarPronto,
          onAnimazioneCompletata: _animazioneFinita,
        );
      },
    );
  }
}

class _ErroreAvvio extends StatelessWidget {
  const _ErroreAvvio({required this.onRiprova});

  final VoidCallback onRiprova;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SfondoCasa(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(Spazi.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Non è stato possibile avviare Casa.'),
                const SizedBox(height: Spazi.l),
                FilledButton(
                  onPressed: onRiprova,
                  child: const Text('Riprova'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Mentre si legge lo stato da Supabase. Se fallisce, errore e "Riprova".
class _Caricamento extends StatelessWidget {
  const _Caricamento({required this.controller});

  final OnboardingController controller;

  @override
  Widget build(BuildContext context) {
    final errore = controller.errore;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SfondoCasa(
        child: Center(
          child: errore == null || controller.occupato
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(Spazi.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      MessaggioErrore(errore),
                      const SizedBox(height: Spazi.l),
                      FilledButton(
                        onPressed: controller.avvia,
                        child: const Text('Riprova'),
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

/// La schermata della Fase 1: dice se Supabase è configurato.
class _StatoConfigurazione extends StatelessWidget {
  const _StatoConfigurazione({required this.supabaseConfigured});

  final bool supabaseConfigured;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Casa')),
      extendBodyBehindAppBar: true,
      body: SfondoCasa(
        child: Center(
          child: Text(
            supabaseConfigured
                ? 'Supabase configurato ✅'
                : 'Supabase non configurato',
          ),
        ),
      ),
    );
  }
}
