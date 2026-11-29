import 'package:flutter/material.dart';

import '../ui/kit.dart';
import 'onboarding_controller.dart';
import 'widgets.dart';
import 'widgets_autenticazione.dart';

class RecuperoPasswordScreen extends StatefulWidget {
  const RecuperoPasswordScreen({
    super.key,
    required this.controller,
    required this.nuovaPassword,
  });

  final OnboardingController controller;
  final bool nuovaPassword;

  @override
  State<RecuperoPasswordScreen> createState() => _RecuperoPasswordScreenState();
}

class _RecuperoPasswordScreenState extends State<RecuperoPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final _campo = TextEditingController(
    text: widget.nuovaPassword ? '' : widget.controller.emailRecupero,
  );

  @override
  void dispose() {
    _campo.dispose();
    super.dispose();
  }

  void _invia() {
    final controller = widget.controller;
    if (controller.occupato || !_form.currentState!.validate()) return;
    if (widget.nuovaPassword) {
      controller.aggiornaPassword(_campo.text);
    } else {
      controller.inviaLinkRecupero(_campo.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final nuova = widget.nuovaPassword;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final occupato = controller.occupato;
        return LayoutAutenticazione(
          intestazione: IntestazioneAutenticazione(
            titolo: nuova
                ? 'Scegli una nuova password'
                : 'Recupera la password',
            sottotitolo: nuova
                ? 'La password deve avere almeno 8 caratteri.'
                : 'Inserisci l’email che usi per accedere a Casa.',
          ),
          corpo: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Form(
                key: _form,
                child: nuova
                    ? CampoPassword(
                        controller: _campo,
                        nuova: true,
                        etichetta: 'Nuova password',
                        abilitato: !occupato,
                        onInvia: _invia,
                      )
                    : CampoEmail(
                        controller: _campo,
                        abilitato: !occupato,
                        onInvia: _invia,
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
                testo: nuova ? 'Salva password' : 'Invia il link',
                onPressed: occupato ? null : _invia,
                occupato: occupato,
              ),
              const SizedBox(height: Spazi.s),
              TextButton(
                onPressed: occupato
                    ? null
                    : nuova
                    ? controller.esci
                    : controller.vaiAdAccount,
                child: Text(nuova ? 'Annulla ed esci' : 'Torna all’accesso'),
              ),
            ],
          ),
        );
      },
    );
  }
}
