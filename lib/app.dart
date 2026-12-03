import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'avvio/splash_casa.dart';
import 'router/router.dart';
import 'sessione/sessione.dart';
import 'ui/kit.dart';

/// Il risultato dell'avvio. Repository, onboarding e dati precaricati non
/// stanno qui: l'avvio li prepara nei loro provider.
class CasaStartupData {
  const CasaStartupData({required this.supabaseConfigured});

  final bool supabaseConfigured;
}

/// Prepara l'app (Supabase, onboarding, precaricamento) usando i provider
/// del [contenitore].
typedef CaricaCasa = Future<CasaStartupData> Function(
  ProviderContainer contenitore,
);

/// L'app. Va messa dentro un `ProviderScope`.
///
/// - [CasaApp.avvio]: la splash finché [carica] non finisce, poi il router.
/// - [CasaApp]: direttamente il router (o lo stato della configurazione se
///   Supabase non è configurato). Si usa nei test, con i provider già pronti.
class CasaApp extends StatelessWidget {
  const CasaApp({super.key, required this.supabaseConfigured}) : carica = null;

  const CasaApp.avvio({super.key, required CaricaCasa this.carica})
    : supabaseConfigured = false;

  final bool supabaseConfigured;
  final CaricaCasa? carica;

  @override
  Widget build(BuildContext context) {
    final carica = this.carica;
    if (carica != null) return _CasaAvvio(carica: carica);
    return supabaseConfigured
        ? const _AppConRouter()
        : const _AppSemplice(home: _StatoConfigurazione());
  }
}

/// Le impostazioni comuni di tutte le versioni di MaterialApp.
const _titolo = 'Casa';
const _lingua = Locale('it', 'IT');

Widget _cornice(BuildContext context, Widget? child) =>
    CorniceCasa(child: child!);

/// L'app prima del router: splash, errore di avvio, configurazione.
class _AppSemplice extends StatelessWidget {
  const _AppSemplice({super.key, required this.home});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: _titolo,
      theme: temaChiaro,
      darkTheme: temaScuro,
      themeMode: ThemeMode.system,
      locale: _lingua,
      supportedLocales: const [_lingua],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: _cornice,
      home: home,
    );
  }
}

/// L'app con il router unico (A5): onboarding, Home, Wallet, Profilo.
class _AppConRouter extends ConsumerWidget {
  const _AppConRouter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: _titolo,
      theme: temaChiaro,
      darkTheme: temaScuro,
      themeMode: ThemeMode.system,
      locale: _lingua,
      supportedLocales: const [_lingua],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: _cornice,
      routerConfig: ref.watch(routerProvider),
    );
  }
}

class _CasaAvvio extends StatefulWidget {
  const _CasaAvvio({required this.carica});

  final CaricaCasa carica;

  @override
  State<_CasaAvvio> createState() => _CasaAvvioState();
}

class _CasaAvvioState extends State<_CasaAvvio> {
  late final ProviderContainer _contenitore;
  late Future<CasaStartupData> _caricamento;
  var _animazioneCompletata = false;
  String? _avatarInPrecaricamento;
  String? _avatarPrecaricato;

  @override
  void initState() {
    super.initState();
    _contenitore = ProviderScope.containerOf(context, listen: false);
    _caricamento = widget.carica(_contenitore);
  }

  void _riprova() {
    _avatarInPrecaricamento = null;
    _avatarPrecaricato = null;
    setState(() => _caricamento = widget.carica(_contenitore));
  }

  /// Il percorso della foto del profilo, se l'avvio ha riconosciuto l'utente.
  String? _percorsoAvatar(CasaStartupData dati) => dati.supabaseConfigured
      ? _contenitore.read(sessioneCorrenteProvider).profilo?.fotoPath
      : null;

  void _avviaPrecaricamentoAvatar(BuildContext context, CasaStartupData dati) {
    final percorso = _percorsoAvatar(dati);
    if (percorso == null || percorso == _avatarInPrecaricamento) return;
    _avatarInPrecaricamento = percorso;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_precaricaAvatar(context, percorso));
    });
  }

  Future<void> _precaricaAvatar(BuildContext context, String percorso) async {
    try {
      final url = await _contenitore
          .read(sessioneCorrenteProvider.notifier)
          .fotoUrl(percorso);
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
        final dati = snapshot.data;
        final percorsoAvatar = dati == null ? null : _percorsoAvatar(dati);
        final avatarPronto =
            percorsoAvatar == null || percorsoAvatar == _avatarPrecaricato;
        if (dati != null && _animazioneCompletata && avatarPronto) {
          return dati.supabaseConfigured
              ? const _AppConRouter(key: ValueKey('router'))
              : const _AppSemplice(
                  key: ValueKey('avvio'),
                  home: _StatoConfigurazione(),
                );
        }
        return _AppSemplice(
          key: const ValueKey('avvio'),
          home: Builder(
            builder: (context) {
              if (dati != null) _avviaPrecaricamentoAvatar(context, dati);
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
          ),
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

/// Supabase non è configurato (manca `env/dev.json`): l'app non può partire.
class _StatoConfigurazione extends StatelessWidget {
  const _StatoConfigurazione();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text('Casa')),
      extendBodyBehindAppBar: true,
      body: const SfondoCasa(
        child: Center(child: Text('Supabase non configurato')),
      ),
    );
  }
}
