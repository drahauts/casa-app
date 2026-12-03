// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'spese_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(speseRepository)
final speseRepositoryProvider = SpeseRepositoryProvider._();

final class SpeseRepositoryProvider
    extends
        $FunctionalProvider<SpeseRepository, SpeseRepository, SpeseRepository>
    with $Provider<SpeseRepository> {
  SpeseRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'speseRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$speseRepositoryHash();

  @$internal
  @override
  $ProviderElement<SpeseRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SpeseRepository create(Ref ref) {
    return speseRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SpeseRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SpeseRepository>(value),
    );
  }
}

String _$speseRepositoryHash() => r'65cb7e7ed370059000c1be4c0cc981887aa4c31b';
