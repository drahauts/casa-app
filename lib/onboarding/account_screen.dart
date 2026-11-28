import 'package:flutter/material.dart';

import '../core/validators.dart';
import '../ui/kit.dart';
import 'onboarding_controller.dart';
import 'widgets.dart';

enum _Modalita { registrazione, accesso }

/// Crea un account oppure accedi con email e password.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, required this.controller});

  final OnboardingController controller;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  var _modalita = _Modalita.registrazione;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _invia() {
    if (!_form.currentState!.validate()) return;
    final email = _email.text.trim();
    final password = _password.text;
    if (_modalita == _Modalita.registrazione) {
      widget.controller.registrati(email, password);
    } else {
      widget.controller.accedi(email, password);
    }
  }

  @override
  Widget build(BuildContext context) {
    final registrazione = _modalita == _Modalita.registrazione;
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        return SchermataOnboarding(
          passo: 0,
          titolo: registrazione ? 'Crea account' : 'Accedi',
          frase: 'Ti serve per ritrovare i tuoi dati su ogni telefono.',
          corpo: SingleChildScrollView(
            padding: const EdgeInsets.all(Spazi.l),
            child: Form(
              key: _form,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<_Modalita>(
                      segments: const [
                        ButtonSegment(
                          value: _Modalita.registrazione,
                          label: Text('Crea account'),
                        ),
                        ButtonSegment(
                          value: _Modalita.accesso,
                          label: Text('Accedi'),
                        ),
                      ],
                      selected: {_modalita},
                      onSelectionChanged: controller.occupato
                          ? null
                          : (scelta) =>
                                setState(() => _modalita = scelta.first),
                    ),
                    const SizedBox(height: Spazi.xl),
                    TextFormField(
                      controller: _email,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        errorMaxLines: 2,
                      ),
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      validator: validaEmail,
                    ),
                    const SizedBox(height: Spazi.l),
                    TextFormField(
                      controller: _password,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        errorMaxLines: 2,
                      ),
                      obscureText: true,
                      autofillHints: [
                        registrazione
                            ? AutofillHints.newPassword
                            : AutofillHints.password,
                      ],
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) {
                        if (!controller.occupato) _invia();
                      },
                      validator: validaPassword,
                    ),
                    const SizedBox(height: Spazi.l),
                    MessaggioErrore(controller.errore),
                    const SizedBox(height: Spazi.s),
                    FilledButton(
                      key: const Key('account-invia'),
                      onPressed: controller.occupato ? null : _invia,
                      child: EtichettaPulsante(
                        testo: registrazione ? 'Registrati' : 'Accedi',
                        occupato: controller.occupato,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
