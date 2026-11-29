import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/validators.dart';
import '../ui/kit.dart';

class IntestazioneAutenticazione extends StatelessWidget {
  const IntestazioneAutenticazione({
    super.key,
    required this.titolo,
    required this.sottotitolo,
    this.illustrazione,
  });

  final String titolo;
  final String sottotitolo;
  final String? illustrazione;

  @override
  Widget build(BuildContext context) {
    final testi = Theme.of(context).textTheme;
    final asset = illustrazione;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (asset != null) ...[
          SizedBox.square(
            dimension: Misure.illustrazioneAutenticazione,
            child: Image.asset(
              asset,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(height: Spazi.l),
        ],
        Semantics(
          header: true,
          child: Text(
            titolo,
            style: testi.headlineSmall,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: Spazi.s),
        Text(
          sottotitolo,
          style: testi.bodyMedium?.copyWith(
            color: CasaColori.of(context).testoSecondario,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class LayoutAutenticazione extends StatelessWidget {
  const LayoutAutenticazione({
    super.key,
    required this.intestazione,
    required this.corpo,
  });

  final Widget intestazione;
  final Widget corpo;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SfondoCasa(
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Spazi.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                intestazione,
                const SizedBox(height: Spazi.xl),
                corpo,
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class CampoEmail extends StatelessWidget {
  const CampoEmail({
    super.key,
    required this.controller,
    required this.abilitato,
    this.onInvia,
  });

  final TextEditingController controller;
  final bool abilitato;
  final VoidCallback? onInvia;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    enabled: abilitato,
    decoration: const InputDecoration(
      labelText: 'Email',
      prefixIcon: Icon(Icons.mail_outline_rounded),
      errorMaxLines: 2,
    ),
    keyboardType: TextInputType.emailAddress,
    autofillHints: const [AutofillHints.email],
    autocorrect: false,
    textInputAction: onInvia == null
        ? TextInputAction.next
        : TextInputAction.done,
    onFieldSubmitted: onInvia == null ? null : (_) => onInvia!(),
    validator: validaEmail,
  );
}

class CampoPassword extends StatefulWidget {
  const CampoPassword({
    super.key,
    required this.controller,
    required this.nuova,
    required this.abilitato,
    required this.onInvia,
    this.etichetta = 'Password',
  });

  final TextEditingController controller;
  final bool nuova;
  final bool abilitato;
  final VoidCallback onInvia;
  final String etichetta;

  @override
  State<CampoPassword> createState() => _CampoPasswordState();
}

class _CampoPasswordState extends State<CampoPassword> {
  bool _nascosta = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    enabled: widget.abilitato,
    decoration: InputDecoration(
      labelText: widget.etichetta,
      errorMaxLines: 2,
      prefixIcon: const Icon(Icons.lock_outline_rounded),
      suffixIcon: IconButton(
        tooltip: _nascosta ? 'Mostra password' : 'Nascondi password',
        onPressed: widget.abilitato
            ? () => setState(() => _nascosta = !_nascosta)
            : null,
        icon: Icon(
          _nascosta ? Icons.visibility_off_rounded : Icons.visibility_rounded,
        ),
      ),
    ),
    obscureText: _nascosta,
    autocorrect: false,
    enableSuggestions: false,
    autofillHints: [
      widget.nuova ? AutofillHints.newPassword : AutofillHints.password,
    ],
    textInputAction: TextInputAction.done,
    onFieldSubmitted: (_) => widget.onInvia(),
    validator: widget.nuova
        ? validaPassword
        : (valore) => (valore ?? '').isEmpty ? 'Inserisci la password' : null,
  );
}

class AlternativeSocial extends StatelessWidget {
  const AlternativeSocial({
    super.key,
    required this.onApple,
    required this.onGoogle,
  });

  final VoidCallback? onApple;
  final VoidCallback? onGoogle;

  @override
  Widget build(BuildContext context) {
    final colori = CasaColori.of(context);
    final google = !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS
        ? Immagini.googleIos
        : Immagini.google;
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Divider(color: colori.vetroBordo)),
            const SizedBox(width: Spazi.m),
            Text('oppure', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(width: Spazi.m),
            Expanded(child: Divider(color: colori.vetroBordo)),
          ],
        ),
        const SizedBox(height: Spazi.m),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _PulsanteSocial('Continua con Apple', Immagini.apple, onApple),
            const SizedBox(width: Spazi.l),
            _PulsanteSocial('Continua con Google', google, onGoogle),
          ],
        ),
      ],
    );
  }
}

class _PulsanteSocial extends StatelessWidget {
  const _PulsanteSocial(this.etichetta, this.asset, this.onPressed);

  final String etichetta;
  final String asset;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: etichetta,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      padding: EdgeInsets.zero,
      fixedSize: const Size.square(Misure.pulsanteSocial),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Raggi.medio),
      ),
    ),
    icon: Opacity(
      opacity: onPressed == null ? Misure.opacitaDisabilitato : 1,
      child: Image.asset(
        asset,
        width: Misure.pulsanteSocial,
        height: Misure.pulsanteSocial,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    ),
  );
}

class CollegamentoAutenticazione extends StatelessWidget {
  const CollegamentoAutenticazione({
    super.key,
    required this.domanda,
    required this.azione,
    required this.onPressed,
  });

  final String domanda;
  final String azione;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(domanda, textAlign: TextAlign.center),
      TextButton(onPressed: onPressed, child: Text(azione)),
    ],
  );
}
