import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../allegati/allegati_repository.dart';
import '../allegati/sceglitore_file.dart';
import '../attivita/attivita.dart';
import '../attivita/attivita_controller.dart';
import '../attivita/attivita_form_page.dart';
import '../attivita/attivita_repository.dart';
import '../avvio/precaricamento_casa.dart';
import '../core/orologio.dart';
import '../sessione/sessione.dart';
import '../spese/modifica_spesa_page.dart';
import '../spese/spesa.dart';
import '../spese/spese_controller.dart';
import '../spese/spese_repository.dart';

part 'moduli_casa.g.dart';

/// Le spese della Casa [homeId], condivise da Wallet e Attività (il modulo
/// di un'attività può aprire una spesa collegata).
///
/// Si chiude quando nessuna pagina lo usa più: cambiando sessione o Casa le
/// pagine si ricreano e con loro il controller (P7). Se l'avvio l'ha già
/// caricato per questa sessione e questa Casa, si usa quello.
@riverpod
SpeseController speseCasa(Ref ref, String homeId) {
  final precaricato = ref
      .read(precaricatiProvider)
      ?.prendiSpese(homeId, ref.read(sessioneCorrenteProvider));
  final controller =
      precaricato ??
      (SpeseController(
        repository: ref.read(speseRepositoryProvider),
        homeId: homeId,
        adesso: ref.read(adessoProvider),
      )..carica());
  ref.onDispose(controller.dispose);
  return controller;
}

/// Le attività della Casa [homeId], condivise da Attività e dalla Dashboard
/// del Wallet. Stesse regole di [speseCasa].
@riverpod
AttivitaController attivitaCasa(Ref ref, String homeId) {
  final precaricato = ref
      .read(precaricatiProvider)
      ?.prendiAttivita(homeId, ref.read(sessioneCorrenteProvider));
  final controller =
      precaricato ??
      (AttivitaController(
        repository: ref.read(attivitaRepositoryProvider),
        allegati: ref.read(allegatiRepositoryProvider(homeId)),
      )..carica());
  ref.onDispose(controller.dispose);
  return controller;
}

/// Il modulo di un'attività della Casa [homeId]: nuova se [attivita] è null.
/// Si aspetta la chiusura, così chi lo apre può rileggere i dati.
///
/// Chi chiama deve tenere in vita [speseCasaProvider] e
/// [attivitaCasaProvider] (con `ref.watch`) finché la pagina è aperta.
Future<void> apriAttivita(
  BuildContext context,
  WidgetRef ref,
  String homeId, [
  Attivita? attivita,
]) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => AttivitaFormPage(
        controller: ref.read(attivitaCasaProvider(homeId)),
        allegati: ref.read(allegatiRepositoryProvider(homeId)),
        sceglitore: ref.read(sceglitoreFileProvider),
        attivita: attivita,
        utenteId: ref.read(sessioneCorrenteProvider).profilo?.id,
        nomiMembri: nomiMembri(ref),
        spese: ref.read(speseRepositoryProvider),
        apriSpesa: ({Spesa? spesa, Attivita? attivitaIniziale}) => apriSpesa(
          context,
          ref,
          homeId,
          spesa: spesa,
          attivitaIniziale: attivitaIniziale,
        ),
      ),
    ),
  );
}

/// Il modulo di una spesa della Casa [homeId]: nuova se [spesa] è null.
/// Come [apriAttivita], si aspetta la chiusura.
Future<void> apriSpesa(
  BuildContext context,
  WidgetRef ref,
  String homeId, {
  Spesa? spesa,
  Attivita? attivitaIniziale,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => ModificaSpesaPage(
        controller: ref.read(speseCasaProvider(homeId)),
        spesa: spesa,
        attivitaIniziale: attivitaIniziale,
        attivita: ref.read(attivitaRepositoryProvider),
        allegati: ref.read(allegatiRepositoryProvider(homeId)),
        sceglitore: ref.read(sceglitoreFileProvider),
        apriAttivita: (attivita) =>
            apriAttivita(context, ref, homeId, attivita),
      ),
    ),
  );
}

/// Per "Fatta da …": per ora si conosce solo il nome di chi usa l'app
/// (la lista dei membri arriva con la casa condivisa, Fase 7).
Map<String, String> nomiMembri(WidgetRef ref) {
  final profilo = ref.read(sessioneCorrenteProvider).profilo;
  return profilo == null ? const {} : {profilo.id: profilo.nome};
}
