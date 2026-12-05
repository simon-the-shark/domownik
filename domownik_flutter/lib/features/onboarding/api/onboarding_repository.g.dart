// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Creating or joining a household needs the server once (the shared space lives there); everything after is local.

@ProviderFor(OnboardingRepository)
final onboardingRepositoryProvider = OnboardingRepositoryProvider._();

/// Creating or joining a household needs the server once (the shared space lives there); everything after is local.
final class OnboardingRepositoryProvider extends $NotifierProvider<OnboardingRepository, void> {
  /// Creating or joining a household needs the server once (the shared space lives there); everything after is local.
  OnboardingRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onboardingRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onboardingRepositoryHash();

  @$internal
  @override
  OnboardingRepository create() => OnboardingRepository();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$onboardingRepositoryHash() => r'86b2cf8310b86e6c69136867a00aba0051f20ae9';

/// Creating or joining a household needs the server once (the shared space lives there); everything after is local.

abstract class _$OnboardingRepository extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
