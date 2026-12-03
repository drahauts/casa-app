// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'preferenze.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Le preferenze salvate sul telefono. L'avvio le aspetta
/// (`ref.read(preferenzeProvider.future)`) prima di leggere l'accesso.

@ProviderFor(preferenze)
final preferenzeProvider = PreferenzeProvider._();

/// Le preferenze salvate sul telefono. L'avvio le aspetta
/// (`ref.read(preferenzeProvider.future)`) prima di leggere l'accesso.

final class PreferenzeProvider
    extends
        $FunctionalProvider<
          AsyncValue<SharedPreferences>,
          SharedPreferences,
          FutureOr<SharedPreferences>
        >
    with
        $FutureModifier<SharedPreferences>,
        $FutureProvider<SharedPreferences> {
  /// Le preferenze salvate sul telefono. L'avvio le aspetta
  /// (`ref.read(preferenzeProvider.future)`) prima di leggere l'accesso.
  PreferenzeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'preferenzeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$preferenzeHash();

  @$internal
  @override
  $FutureProviderElement<SharedPreferences> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<SharedPreferences> create(Ref ref) {
    return preferenze(ref);
  }
}

String _$preferenzeHash() => r'65518355aff7262d84d9eec6ef80b6ef86c9635e';
