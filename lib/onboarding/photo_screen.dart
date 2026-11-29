import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/app_exception.dart';
import '../ui/kit.dart';
import 'onboarding_controller.dart';
import 'widgets.dart';

/// Foto del profilo, facoltativa. Qui si salva il profilo (nome + foto).
class PhotoScreen extends StatefulWidget {
  const PhotoScreen({
    super.key,
    required this.controller,
    required this.scegliFoto,
  });

  final OnboardingController controller;

  /// Apre la galleria. Si passa dall'esterno, così nei test si usa un fake.
  final Future<XFile?> Function() scegliFoto;

  @override
  State<PhotoScreen> createState() => _PhotoScreenState();
}

class _PhotoScreenState extends State<PhotoScreen> {
  Uint8List? _byte;
  String? _estensione;
  String? _erroreScelta;

  Future<void> _scegli() async {
    try {
      final foto = await widget.scegliFoto();
      if (foto == null) return; // scelta annullata
      final byte = await foto.readAsBytes();
      final nome = foto.name;
      final punto = nome.lastIndexOf('.');
      setState(() {
        _byte = byte;
        _estensione = punto == -1
            ? 'jpg'
            : nome.substring(punto + 1).toLowerCase();
        _erroreScelta = null;
      });
    } catch (_) {
      setState(() => _erroreScelta = AppException.generico.messaggio);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final controller = widget.controller;
        final occupato = controller.occupato;
        final byte = _byte;
        return SchermataOnboarding(
          passo: 1,
          titolo: 'La tua foto',
          frase: 'Facoltativa: la vedranno le persone della tua casa.',
          corpo: SingleChildScrollView(
            padding: const EdgeInsets.all(Spazi.l),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: AvatarCasa(
                    // La chiave c'è solo con la foto: i test la cercano.
                    key: byte == null ? null : const Key('anteprima-foto'),
                    nome: controller.nomeInBozza ?? '',
                    foto: byte == null ? null : MemoryImage(byte),
                    dimensione: Misure.avatarGrande,
                  ),
                ),
                const SizedBox(height: Spazi.xl),
                OutlinedButton.icon(
                  onPressed: occupato ? null : _scegli,
                  icon: const Icon(Icons.photo_library_rounded),
                  label: Text(byte == null ? 'Scegli una foto' : 'Cambia foto'),
                ),
                const SizedBox(height: Spazi.l),
                MessaggioErrore(_erroreScelta ?? controller.errore),
                const SizedBox(height: Spazi.s),
                if (byte != null)
                  FilledButton(
                    onPressed: occupato
                        ? null
                        : () => controller.salvaProfilo(
                            foto: byte,
                            estensioneFoto: _estensione,
                          ),
                    child: EtichettaPulsante(
                      testo: 'Continua',
                      occupato: occupato,
                    ),
                  ),
                TextButton(
                  onPressed: occupato ? null : () => controller.salvaProfilo(),
                  child: const Text('Salta'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
