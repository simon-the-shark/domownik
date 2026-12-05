// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'household_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The household and its members from the local database; updates when either table changes (also from sync).

@ProviderFor(householdState)
final householdStateProvider = HouseholdStateProvider._();

/// The household and its members from the local database; updates when either table changes (also from sync).

final class HouseholdStateProvider
    extends $FunctionalProvider<AsyncValue<HouseholdState>, HouseholdState, Stream<HouseholdState>>
    with $FutureModifier<HouseholdState>, $StreamProvider<HouseholdState> {
  /// The household and its members from the local database; updates when either table changes (also from sync).
  HouseholdStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'householdStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$householdStateHash();

  @$internal
  @override
  $StreamProviderElement<HouseholdState> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<HouseholdState> create(Ref ref) {
    return householdState(ref);
  }
}

String _$householdStateHash() => r'5aafb9dae4e63228d7abd915aa79f3f140b6c711';

/// Household-wide actions for screens and other repositories.

@ProviderFor(HouseholdActions)
final householdActionsProvider = HouseholdActionsProvider._();

/// Household-wide actions for screens and other repositories.
final class HouseholdActionsProvider extends $NotifierProvider<HouseholdActions, void> {
  /// Household-wide actions for screens and other repositories.
  HouseholdActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'householdActionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$householdActionsHash();

  @$internal
  @override
  HouseholdActions create() => HouseholdActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$householdActionsHash() => r'6fc2ffec4262cc5b4ac210e68be9a9077dc0b919';

/// Household-wide actions for screens and other repositories.

abstract class _$HouseholdActions extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
