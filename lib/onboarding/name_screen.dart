import 'package:flutter/material.dart';

import '../core/validators.dart';
import '../ui/kit.dart';
import 'onboarding_controller.dart';
import 'widgets.dart';

/// Chiede il nome. Non salva niente: il profilo si salva dopo la foto.
class NameScreen extends StatefulWidget {
  const NameScreen({super.key, required this.controller});

  final OnboardingController controller;

  @override
  State<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends State<NameScreen> {
  final _form = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.controller.nomeInBozza);

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  void _avanti() {
    if (!_form.currentState!.validate()) return;
    widget.controller.impostaNome(_nome.text);
  }

  @override
  Widget build(BuildContext context) {
    return SchermataOnboarding(
      passo: 0,
      titolo: 'Come ti chiami?',
      frase: 'Così gli altri della casa sapranno chi sei.',
      corpo: SingleChildScrollView(
        padding: const EdgeInsets.all(Spazi.l),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nome,
                decoration: const InputDecoration(
                  labelText: 'Il tuo nome',
                  errorMaxLines: 2,
                ),
                textCapitalization: TextCapitalization.words,
                autofillHints: const [AutofillHints.givenName],
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _avanti(),
                validator: validaNome,
              ),
              const SizedBox(height: Spazi.xl),
              FilledButton(onPressed: _avanti, child: const Text('Avanti')),
            ],
          ),
        ),
      ),
    );
  }
}
