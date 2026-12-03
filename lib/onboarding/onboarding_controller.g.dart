// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// L'onboarding dell'app, con i repository e la sessione dai provider.

@ProviderFor(onboardingController)
final onboardingControllerProvider = OnboardingControllerProvider._();

/// L'onboarding dell'app, con i repository e la sessione dai provider.

final class OnboardingControllerProvider
    extends
        $FunctionalProvider<
          OnboardingController,
          OnboardingController,
          OnboardingController
        >
    with $Provider<OnboardingController> {
  /// L'onboarding dell'app, con i repository e la sessione dai provider.
  OnboardingControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onboardingControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onboardingControllerHash();

  @$internal
  @override
  $ProviderElement<OnboardingController> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OnboardingController create(Ref ref) {
    return onboardingController(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OnboardingController value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OnboardingController>(value),
    );
  }
}

String _$onboardingControllerHash() =>
    r'ada15bfb3472a4e3c8878c8871d2c0d697db6526';
