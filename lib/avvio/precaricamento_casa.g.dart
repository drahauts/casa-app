// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'precaricamento_casa.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// I dati precaricati dall'avvio, finché non cambia la sessione: dopo
/// un'uscita o un nuovo accesso non restano liste della Casa precedente.

@ProviderFor(Precaricati)
final precaricatiProvider = PrecaricatiProvider._();

/// I dati precaricati dall'avvio, finché non cambia la sessione: dopo
/// un'uscita o un nuovo accesso non restano liste della Casa precedente.
final class PrecaricatiProvider
    extends $NotifierProvider<Precaricati, DatiCasaPrecaricati?> {
  /// I dati precaricati dall'avvio, finché non cambia la sessione: dopo
  /// un'uscita o un nuovo accesso non restano liste della Casa precedente.
  PrecaricatiProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'precaricatiProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$precaricatiHash();

  @$internal
  @override
  Precaricati create() => Precaricati();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DatiCasaPrecaricati? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DatiCasaPrecaricati?>(value),
    );
  }
}

String _$precaricatiHash() => r'a0373fb6a4d4892434700eff418941b4958d9c9a';

/// I dati precaricati dall'avvio, finché non cambia la sessione: dopo
/// un'uscita o un nuovo accesso non restano liste della Casa precedente.

abstract class _$Precaricati extends $Notifier<DatiCasaPrecaricati?> {
  DatiCasaPrecaricati? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<DatiCasaPrecaricati?, DatiCasaPrecaricati?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<DatiCasaPrecaricati?, DatiCasaPrecaricati?>,
              DatiCasaPrecaricati?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
