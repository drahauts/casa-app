// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'allegati_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gli allegati di una Casa: i percorsi del bucket iniziano con il suo id.
/// Chi lo usa passa l'id della Casa attiva (vedi `sessioneCorrenteProvider`).

@ProviderFor(allegatiRepository)
final allegatiRepositoryProvider = AllegatiRepositoryFamily._();

/// Gli allegati di una Casa: i percorsi del bucket iniziano con il suo id.
/// Chi lo usa passa l'id della Casa attiva (vedi `sessioneCorrenteProvider`).

final class AllegatiRepositoryProvider
    extends
        $FunctionalProvider<
          AllegatiRepository,
          AllegatiRepository,
          AllegatiRepository
        >
    with $Provider<AllegatiRepository> {
  /// Gli allegati di una Casa: i percorsi del bucket iniziano con il suo id.
  /// Chi lo usa passa l'id della Casa attiva (vedi `sessioneCorrenteProvider`).
  AllegatiRepositoryProvider._({
    required AllegatiRepositoryFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'allegatiRepositoryProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$allegatiRepositoryHash();

  @override
  String toString() {
    return r'allegatiRepositoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<AllegatiRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AllegatiRepository create(Ref ref) {
    final argument = this.argument as String;
    return allegatiRepository(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AllegatiRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AllegatiRepository>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is AllegatiRepositoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$allegatiRepositoryHash() =>
    r'855925bccecad8c2f80ac22b7ca7837e227ecdb2';

/// Gli allegati di una Casa: i percorsi del bucket iniziano con il suo id.
/// Chi lo usa passa l'id della Casa attiva (vedi `sessioneCorrenteProvider`).

final class AllegatiRepositoryFamily extends $Family
    with $FunctionalFamilyOverride<AllegatiRepository, String> {
  AllegatiRepositoryFamily._()
    : super(
        retry: null,
        name: r'allegatiRepositoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// Gli allegati di una Casa: i percorsi del bucket iniziano con il suo id.
  /// Chi lo usa passa l'id della Casa attiva (vedi `sessioneCorrenteProvider`).

  AllegatiRepositoryProvider call(String homeId) =>
      AllegatiRepositoryProvider._(argument: homeId, from: this);

  @override
  String toString() => r'allegatiRepositoryProvider';
}
