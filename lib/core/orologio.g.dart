// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'orologio.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// L'orologio dell'app: nei test si sostituisce con una data fissa.

@ProviderFor(adesso)
final adessoProvider = AdessoProvider._();

/// L'orologio dell'app: nei test si sostituisce con una data fissa.

final class AdessoProvider
    extends
        $FunctionalProvider<
          DateTime Function(),
          DateTime Function(),
          DateTime Function()
        >
    with $Provider<DateTime Function()> {
  /// L'orologio dell'app: nei test si sostituisce con una data fissa.
  AdessoProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'adessoProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$adessoHash();

  @$internal
  @override
  $ProviderElement<DateTime Function()> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DateTime Function() create(Ref ref) {
    return adesso(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DateTime Function() value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DateTime Function()>(value),
    );
  }
}

String _$adessoHash() => r'4a7dbbeb0506f7d38a49461e570f77a7944c239c';
