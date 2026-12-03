// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'moduli_casa.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Le spese della Casa [homeId], condivise da Wallet e Attività (il modulo
/// di un'attività può aprire una spesa collegata).
///
/// Si chiude quando nessuna pagina lo usa più: cambiando sessione o Casa le
/// pagine si ricreano e con loro il controller (P7). Se l'avvio l'ha già
/// caricato per questa sessione e questa Casa, si usa quello.

@ProviderFor(speseCasa)
final speseCasaProvider = SpeseCasaFamily._();

/// Le spese della Casa [homeId], condivise da Wallet e Attività (il modulo
/// di un'attività può aprire una spesa collegata).
///
/// Si chiude quando nessuna pagina lo usa più: cambiando sessione o Casa le
/// pagine si ricreano e con loro il controller (P7). Se l'avvio l'ha già
/// caricato per questa sessione e questa Casa, si usa quello.

final class SpeseCasaProvider
    extends
        $FunctionalProvider<SpeseController, SpeseController, SpeseController>
    with $Provider<SpeseController> {
  /// Le spese della Casa [homeId], condivise da Wallet e Attività (il modulo
  /// di un'attività può aprire una spesa collegata).
  ///
  /// Si chiude quando nessuna pagina lo usa più: cambiando sessione o Casa le
  /// pagine si ricreano e con loro il controller (P7). Se l'avvio l'ha già
  /// caricato per questa sessione e questa Casa, si usa quello.
  SpeseCasaProvider._({
    required SpeseCasaFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'speseCasaProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$speseCasaHash();

  @override
  String toString() {
    return r'speseCasaProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<SpeseController> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SpeseController create(Ref ref) {
    final argument = this.argument as String;
    return speseCasa(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SpeseController value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SpeseController>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is SpeseCasaProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$speseCasaHash() => r'b332f03514c89a57f29a7cc2bfee4b2b137be7cc';

/// Le spese della Casa [homeId], condivise da Wallet e Attività (il modulo
/// di un'attività può aprire una spesa collegata).
///
/// Si chiude quando nessuna pagina lo usa più: cambiando sessione o Casa le
/// pagine si ricreano e con loro il controller (P7). Se l'avvio l'ha già
/// caricato per questa sessione e questa Casa, si usa quello.

final class SpeseCasaFamily extends $Family
    with $FunctionalFamilyOverride<SpeseController, String> {
  SpeseCasaFamily._()
    : super(
        retry: null,
        name: r'speseCasaProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Le spese della Casa [homeId], condivise da Wallet e Attività (il modulo
  /// di un'attività può aprire una spesa collegata).
  ///
  /// Si chiude quando nessuna pagina lo usa più: cambiando sessione o Casa le
  /// pagine si ricreano e con loro il controller (P7). Se l'avvio l'ha già
  /// caricato per questa sessione e questa Casa, si usa quello.

  SpeseCasaProvider call(String homeId) =>
      SpeseCasaProvider._(argument: homeId, from: this);

  @override
  String toString() => r'speseCasaProvider';
}

/// Le attività della Casa [homeId], condivise da Attività e dalla Dashboard
/// del Wallet. Stesse regole di [speseCasa].

@ProviderFor(attivitaCasa)
final attivitaCasaProvider = AttivitaCasaFamily._();

/// Le attività della Casa [homeId], condivise da Attività e dalla Dashboard
/// del Wallet. Stesse regole di [speseCasa].

final class AttivitaCasaProvider
    extends
        $FunctionalProvider<
          AttivitaController,
          AttivitaController,
          AttivitaController
        >
    with $Provider<AttivitaController> {
  /// Le attività della Casa [homeId], condivise da Attività e dalla Dashboard
  /// del Wallet. Stesse regole di [speseCasa].
  AttivitaCasaProvider._({
    required AttivitaCasaFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'attivitaCasaProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$attivitaCasaHash();

  @override
  String toString() {
    return r'attivitaCasaProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AttivitaController> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AttivitaController create(Ref ref) {
    final argument = this.argument as String;
    return attivitaCasa(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AttivitaController value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AttivitaController>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AttivitaCasaProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$attivitaCasaHash() => r'5c5196d9743d709047bd5abed94eaeecbc66b6cd';

/// Le attività della Casa [homeId], condivise da Attività e dalla Dashboard
/// del Wallet. Stesse regole di [speseCasa].

final class AttivitaCasaFamily extends $Family
    with $FunctionalFamilyOverride<AttivitaController, String> {
  AttivitaCasaFamily._()
    : super(
        retry: null,
        name: r'attivitaCasaProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Le attività della Casa [homeId], condivise da Attività e dalla Dashboard
  /// del Wallet. Stesse regole di [speseCasa].

  AttivitaCasaProvider call(String homeId) =>
      AttivitaCasaProvider._(argument: homeId, from: this);

  @override
  String toString() => r'attivitaCasaProvider';
}
