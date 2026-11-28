import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/validators.dart';
import '../ui/kit.dart';
import 'onboarding_controller.dart';
import 'widgets.dart';

/// Crea una casa nuova oppure entra in una casa esistente con il codice.
class HomeChoiceScreen extends StatefulWidget {
  const HomeChoiceScreen({super.key, required this.controller});

  final OnboardingController controller;

  @override
  State<HomeChoiceScreen> createState() => _HomeChoiceScreenState();
}

class _HomeChoiceScreenState extends State<HomeChoiceScreen> {
  final _formCrea = GlobalKey<FormState>();
  final _formEntra = GlobalKey<FormState>();
  final _nomeCasa = TextEditingController();
  final _codice = TextEditingController();

  @override
  void dispose() {
    _nomeCasa.dispose();
    _codice.dispose();
    super.dispose();
  }

  void _crea() {
    if (!_formCrea.currentState!.validate()) return;
    widget.controller.creaCasa(_nomeCasa.text.trim());
  }

  void _entra() {
    if (!_formEntra.currentState!.validate()) return;
    widget.controller.entraConCodice(normalizzaCodice(_codice.text));
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final controller = widget.controller;
          final occupato = controller.occupato;
          return SchermataOnboarding(
            passo: 3,
            titolo: 'La tua casa',
            corpo: Column(
              children: [
                const SizedBox(height: Spazi.m),
                const TabBar(
                  tabs: [
                    Tab(text: 'Crea casa'),
                    Tab(text: 'Entra con un codice'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _Scheda(
                        form: _formCrea,
                        spiegazione: 'Crea la casa e poi invita le altre persone con il codice.',
                        campo: TextFormField(
                          controller: _nomeCasa,
                          decoration: const InputDecoration(
                            labelText: 'Nome della casa',
                            errorMaxLines: 2,
                          ),
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) {
                            if (!occupato) _crea();
                          },
                          validator: validaNomeCasa,
                        ),
                        errore: controller.errore,
                        pulsante: FilledButton(
                          key: const Key('casa-crea'),
                          onPressed: occupato ? null : _crea,
                          child: EtichettaPulsante(
                            testo: 'Crea la casa',
                            occupato: occupato,
                          ),
                        ),
                      ),
                      _Scheda(
                        form: _formEntra,
                        spiegazione: 'Chiedi il codice di 8 caratteri a chi ha creato la casa.',
                        campo: TextFormField(
                          controller: _codice,
                          decoration: const InputDecoration(
                            labelText: 'Codice',
                            errorMaxLines: 2,
                          ),
                          maxLength: 8,
                          autocorrect: false,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: [
                            FilteringTextInputFormatter.deny(RegExp(r'\s')),
                            TextInputFormatter.withFunction(
                              (vecchio, nuovo) => nuovo.copyWith(
                                text: nuovo.text.toUpperCase(),
                              ),
                            ),
                          ],
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) {
                            if (!occupato) _entra();
                          },
                          validator: validaCodice,
                        ),
                        errore: controller.errore,
                        pulsante: FilledButton(
                          key: const Key('casa-entra'),
                          onPressed: occupato ? null : _entra,
                          child: EtichettaPulsante(
                            testo: 'Entra',
                            occupato: occupato,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Scheda extends StatelessWidget {
  const _Scheda({
    required this.form,
    required this.spiegazione,
    required this.campo,
    required this.errore,
    required this.pulsante,
  });

  final GlobalKey<FormState> form;
  final String spiegazione;
  final Widget campo;
  final String? errore;
  final Widget pulsante;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Spazi.l),
      child: Form(
        key: form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(spiegazione, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: Spazi.l),
            campo,
            const SizedBox(height: Spazi.l),
            MessaggioErrore(errore),
            const SizedBox(height: Spazi.s),
            pulsante,
          ],
        ),
      ),
    );
  }
}
