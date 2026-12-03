// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'attivita_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(attivitaRepository)
final attivitaRepositoryProvider = AttivitaRepositoryProvider._();

final class AttivitaRepositoryProvider
    extends
        $FunctionalProvider<
          AttivitaRepository,
          AttivitaRepository,
          AttivitaRepository
        >
    with $Provider<AttivitaRepository> {
  AttivitaRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'attivitaRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$attivitaRepositoryHash();

  @$internal
  @override
  $ProviderElement<AttivitaRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AttivitaRepository create(Ref ref) {
    return attivitaRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AttivitaRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AttivitaRepository>(value),
    );
  }
}

String _$attivitaRepositoryHash() =>
    r'6c1338f0d9abac927d65300415b1e7f08c3fbb2b';
