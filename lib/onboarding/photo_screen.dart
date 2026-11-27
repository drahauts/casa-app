import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/app_exception.dart';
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
        return Scaffold(
          appBar: AppBar(title: const Text('La tua foto')),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 64,
                      child: byte == null
                          ? const Icon(Icons.person, size: 64)
                          : ClipOval(
                              child: Image.memory(
                                byte,
                                key: const Key('anteprima-foto'),
                                width: 128,
                                height: 128,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) =>
                                    const Icon(Icons.broken_image, size: 64),
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Facoltativa: la vedranno le persone della tua casa.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  OutlinedButton.icon(
                    onPressed: occupato ? null : _scegli,
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(
                      byte == null ? 'Scegli una foto' : 'Cambia foto',
                    ),
                  ),
                  const SizedBox(height: 16),
                  MessaggioErrore(_erroreScelta ?? controller.errore),
                  const SizedBox(height: 8),
                  if (byte != null)
                    FilledButton(
                      onPressed: occupato
                          ? null
                          : () => controller.salvaProfilo(
                              foto: byte,
                              estensioneFoto: _estensione,
                            ),
                      child: occupato
                          ? const IndicatoreNelPulsante()
                          : const Text('Continua'),
                    ),
                  TextButton(
                    onPressed: occupato
                        ? null
                        : () => controller.salvaProfilo(),
                    child: const Text('Salta'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
