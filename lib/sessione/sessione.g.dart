// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sessione.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Il servizio della sessione: lo aggiorna l'onboarding mentre fa i suoi
/// passi; Home, Wallet e Profilo lo leggono.

@ProviderFor(SessioneCorrente)
final sessioneCorrenteProvider = SessioneCorrenteProvider._();

/// Il servizio della sessione: lo aggiorna l'onboarding mentre fa i suoi
/// passi; Home, Wallet e Profilo lo leggono.
final class SessioneCorrenteProvider
    extends $NotifierProvider<SessioneCorrente, Sessione> {
  /// Il servizio della sessione: lo aggiorna l'onboarding mentre fa i suoi
  /// passi; Home, Wallet e Profilo lo leggono.
  SessioneCorrenteProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessioneCorrenteProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessioneCorrenteHash();

  @$internal
  @override
  SessioneCorrente create() => SessioneCorrente();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Sessione value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Sessione>(value),
    );
  }
}

String _$sessioneCorrenteHash() => r'e4c54cba1e10a06becca9c65d8752b1306205ecb';

/// Il servizio della sessione: lo aggiorna l'onboarding mentre fa i suoi
/// passi; Home, Wallet e Profilo lo leggono.

abstract class _$SessioneCorrente extends $Notifier<Sessione> {
  Sessione build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Sessione, Sessione>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Sessione, Sessione>,
              Sessione,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
