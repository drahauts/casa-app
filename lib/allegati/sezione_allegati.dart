import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/app_exception.dart';
import '../ui/kit.dart';
import 'allegati_controller.dart';
import 'allegato.dart';
import 'file_scelto.dart';
import 'scelta_fonte.dart';
import 'sceglitore_file.dart';
import 'visore_foto.dart';

typedef ApriUrl = Future<bool> Function(Uri url);

Future<bool> apriUrlEsterno(Uri url) =>
    launchUrl(url, mode: LaunchMode.externalApplication);

class SezioneAllegati extends StatefulWidget {
  const SezioneAllegati({
    super.key,
    required this.controller,
    required this.sceglitore,
    this.apriUrl = apriUrlEsterno,
    this.immagineTitolo,
  });

  /// Un'illustrazione accanto al titolo "Allegati" (la ricevuta nelle spese).
  final String? immagineTitolo;
  final AllegatiController controller;
  final SceglitoreFile sceglitore;
  final ApriUrl apriUrl;

  @override
  State<SezioneAllegati> createState() => _SezioneAllegatiState();
}

class _SezioneAllegatiState extends State<SezioneAllegati> {
  Future<void> _aggiungi() async {
    final fonte = await mostraSceltaFonte(context);
    if (!mounted || fonte == null) return;
    try {
      final file = await widget.sceglitore.scegli(fonte);
      if (file != null) await widget.controller.aggiungi(file);
    } on AppException catch (e) {
      _messaggio(e.messaggio);
    } catch (_) {
      // Per esempio la fotocamera negata (PlatformException).
      _messaggio(AppException.generico.messaggio);
    }
  }

  Future<void> _toccoSalvato(Allegato allegato) async {
    final c = CasaColori.of(context);
    final azione = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => _Foglio(
        titolo: allegato.nomeFile,
        voci: [
          ListTile(
            title: const Text('Apri'),
            leading: const Icon(Icons.open_in_new_rounded),
            minTileHeight: Misure.areaMinima,
            onTap: () => Navigator.pop(context, 'apri'),
          ),
          ListTile(
            title: Text('Elimina', style: TextStyle(color: c.erroreTesto)),
            leading: Icon(Icons.delete_rounded, color: c.erroreTesto),
            minTileHeight: Misure.areaMinima,
            onTap: () => Navigator.pop(context, 'elimina'),
          ),
        ],
      ),
    );
    if (!mounted || azione == null) return;
    if (azione == 'elimina') {
      final conferma = await mostraDialogoConferma(
        context,
        titolo: "Eliminare l'allegato?",
        frase: allegato.nomeFile,
        azione: 'Elimina',
        distruttiva: true,
      );
      if (conferma && mounted) {
        final ok = await widget.controller.elimina(allegato);
        if (ok && mounted) _messaggio('Allegato eliminato');
      }
      return;
    }
    final url = await widget.controller.url(allegato);
    if (!mounted) return;
    if (url == null) {
      _messaggio('Impossibile aprire il file');
      return;
    }
    if (allegato.pdf) {
      bool aperto;
      try {
        aperto = await widget.apriUrl(Uri.parse(url));
      } catch (_) {
        aperto = false;
      }
      if (!aperto && mounted) _messaggio('Impossibile aprire il file');
    } else {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => VisoreFotoPage(url: url, nome: allegato.nomeFile),
        ),
      );
    }
  }

  Future<void> _toccoAttesa(FileScelto file) async {
    final togli = await showModalBottomSheet<bool>(
      context: context,
      builder: (context) => _Foglio(
        titolo: file.nome,
        voci: [
          ListTile(
            title: const Text('Togli'),
            leading: const Icon(Icons.close_rounded),
            minTileHeight: Misure.areaMinima,
            onTap: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (togli == true) widget.controller.togliInAttesa(file);
  }

  void _messaggio(String testo) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(testo)));
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller,
    builder: (context, _) {
      final controller = widget.controller;
      final errore = controller.errore;
      final titolo = Text(
        'Allegati',
        style: Theme.of(context).textTheme.titleMedium,
      );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.immagineTitolo case final percorso?)
            Row(
              children: [
                ImmagineIcona(percorso, dimensione: 24),
                const SizedBox(width: Spazi.s),
                titolo,
              ],
            )
          else
            titolo,
          const SizedBox(height: Spazi.s),
          Wrap(
            spacing: Spazi.s,
            runSpacing: Spazi.s,
            children: [
              for (final allegato in controller.salvati)
                AnteprimaAllegato(
                  nomeFile: allegato.nomeFile,
                  miniatura: switch (controller.miniature[allegato.id]) {
                    final url? => NetworkImage(url),
                    null => null,
                  },
                  onTap: () => _toccoSalvato(allegato),
                ),
              for (final file in controller.inAttesa)
                _Attesa(file: file, onTap: () => _toccoAttesa(file)),
              if (controller.occupato)
                const SizedBox.square(
                  dimension: Misure.anteprimaAllegato,
                  child: Center(child: CircularProgressIndicator()),
                )
              else
                PulsanteAggiungiAllegato(onPressed: _aggiungi),
            ],
          ),
          if (errore != null)
            Padding(
              padding: const EdgeInsets.only(top: Spazi.s),
              child: Text(
                errore,
                style: TextStyle(color: CasaColori.of(context).erroreTesto),
              ),
            ),
        ],
      );
    },
  );
}

/// Il foglio dal basso che si apre toccando un allegato.
class _Foglio extends StatelessWidget {
  const _Foglio({required this.titolo, required this.voci});

  final String titolo;
  final List<Widget> voci;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(Spazi.l, 0, Spazi.l, Spazi.l),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            titolo,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: Spazi.s),
          ...voci,
        ],
      ),
    ),
  );
}

class _Attesa extends StatelessWidget {
  const _Attesa({required this.file, required this.onTap});
  final FileScelto file;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AnteprimaAllegato(
    nomeFile: file.nome,
    miniatura: file.tipoMime.startsWith('image/')
        ? MemoryImage(file.byte)
        : null,
    onTap: onTap,
  );
}
