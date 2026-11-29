import 'package:flutter/material.dart';

import '../auth/auth_repository.dart';
import '../ui/kit.dart';
import 'onboarding_controller.dart';
import 'widgets.dart';
import 'widgets_autenticazione.dart';

/// Due schermate distinte condividono il form di accesso e registrazione.
class AccountScreen extends StatefulWidget {
  const AccountScreen.accesso({super.key, required this.controller})
    : registrazione = false;

  const AccountScreen.registrazione({super.key, required this.controller})
    : registrazione = true;

  final OnboardingController controller;
  final bool registrazione;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _invia() {
    final controller = widget.controller;
    if (controller.occupato || !_form.currentState!.validate()) return;
    if (widget.registrazione) {
      controller.registrati(_email.text.trim(), _password.text);
    } else {
      controller.accedi(_email.text.trim(), _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final registrazione = widget.registrazione;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final occupato = controller.occupato;
        return LayoutAutenticazione(
          intestazione: IntestazioneAutenticazione(
            titolo: registrazione ? 'Crea account' : 'Bentornato!',
            sottotitolo: registrazione
                ? 'Inizia a organizzare la tua casa.'
                : 'Accedi alla tua casa.',
            illustrazione: registrazione
                ? Immagini.portafoglio
                : Immagini.lucchetto,
          ),
          corpo: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Form(
                key: _form,
                child: AutofillGroup(
                  onDisposeAction: AutofillContextAction.cancel,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      CampoEmail(controller: _email, abilitato: !occupato),
                      const SizedBox(height: Spazi.m),
                      CampoPassword(
                        controller: _password,
                        nuova: registrazione,
                        abilitato: !occupato,
                        onInvia: _invia,
                      ),
                    ],
                  ),
                ),
              ),
              if (!registrazione)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: occupato
                        ? null
                        : () => controller.vaiARecupero(_email.text),
                    child: const Text('Password dimenticata?'),
                  ),
                ),
              if (controller.errore case final errore?) ...[
                const SizedBox(height: Spazi.s),
                MessaggioErrore(errore),
              ],
              if (controller.avviso case final avviso?) ...[
                const SizedBox(height: Spazi.s),
                Semantics(
                  liveRegion: true,
                  child: Text(avviso, textAlign: TextAlign.center),
                ),
              ],
              const SizedBox(height: Spazi.l),
              PulsantePrimario(
                key: const Key('account-invia'),
                testo: registrazione ? 'Registrati' : 'Accedi',
                onPressed: occupato ? null : _invia,
                occupato: occupato && controller.socialInCorso == null,
              ),
              const SizedBox(height: Spazi.l),
              if (controller.socialInCorso != null) ...[
                Semantics(
                  liveRegion: true,
                  child: const Text(
                    'Accesso in corso…',
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: Spazi.s),
                const Center(child: CircularProgressIndicator()),
              ],
              AlternativeSocial(
                onApple: occupato
                    ? null
                    : () => controller.accediCon(ProviderSocial.apple),
                onGoogle: occupato
                    ? null
                    : () => controller.accediCon(ProviderSocial.google),
              ),
              const SizedBox(height: Spazi.s),
              CollegamentoAutenticazione(
                domanda: registrazione
                    ? 'Hai già un account?'
                    : 'Non hai un account?',
                azione: registrazione ? 'Accedi' : 'Registrati',
                onPressed: occupato
                    ? null
                    : registrazione
                    ? controller.vaiAdAccount
                    : controller.vaiARegistrazione,
              ),
            ],
          ),
        );
      },
    );
  }
}
