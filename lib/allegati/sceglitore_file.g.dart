// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sceglitore_file.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Fotocamera, galleria e PDF; nei test un finto.

@ProviderFor(sceglitoreFile)
final sceglitoreFileProvider = SceglitoreFileProvider._();

/// Fotocamera, galleria e PDF; nei test un finto.

final class SceglitoreFileProvider
    extends $FunctionalProvider<SceglitoreFile, SceglitoreFile, SceglitoreFile>
    with $Provider<SceglitoreFile> {
  /// Fotocamera, galleria e PDF; nei test un finto.
  SceglitoreFileProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sceglitoreFileProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sceglitoreFileHash();

  @$internal
  @override
  $ProviderElement<SceglitoreFile> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SceglitoreFile create(Ref ref) {
    return sceglitoreFile(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SceglitoreFile value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SceglitoreFile>(value),
    );
  }
}

String _$sceglitoreFileHash() => r'5fb04963e748b579ea3113f47a839fe0a05f3649';
