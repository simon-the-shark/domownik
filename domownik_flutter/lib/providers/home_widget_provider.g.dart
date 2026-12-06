// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_widget_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Everything on the shopping list still to buy, in the order it was added. For the home-screen widget.

@ProviderFor(openShoppingItems)
final openShoppingItemsProvider = OpenShoppingItemsProvider._();

/// Everything on the shopping list still to buy, in the order it was added. For the home-screen widget.

final class OpenShoppingItemsProvider
    extends $FunctionalProvider<AsyncValue<IList<ShoppingItem>>, IList<ShoppingItem>, Stream<IList<ShoppingItem>>>
    with $FutureModifier<IList<ShoppingItem>>, $StreamProvider<IList<ShoppingItem>> {
  /// Everything on the shopping list still to buy, in the order it was added. For the home-screen widget.
  OpenShoppingItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openShoppingItemsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openShoppingItemsHash();

  @$internal
  @override
  $StreamProviderElement<IList<ShoppingItem>> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<IList<ShoppingItem>> create(Ref ref) {
    return openShoppingItems(ref);
  }
}

String _$openShoppingItemsHash() => r'1b8057d520f88b54ab786d80e70ca881eecb3ff7';

/// Tasks not done yet, on every list. For the home-screen widget.

@ProviderFor(openTasks)
final openTasksProvider = OpenTasksProvider._();

/// Tasks not done yet, on every list. For the home-screen widget.

final class OpenTasksProvider extends $FunctionalProvider<AsyncValue<IList<Task>>, IList<Task>, Stream<IList<Task>>>
    with $FutureModifier<IList<Task>>, $StreamProvider<IList<Task>> {
  /// Tasks not done yet, on every list. For the home-screen widget.
  OpenTasksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'openTasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$openTasksHash();

  @$internal
  @override
  $StreamProviderElement<IList<Task>> $createElement($ProviderPointer pointer) => $StreamProviderElement(pointer);

  @override
  Stream<IList<Task>> create(Ref ref) {
    return openTasks(ref);
  }
}

String _$openTasksHash() => r'5a61c355c16acf006ae3f3f14f6ae0d0f8adf6e7';

/// What the home-screen widgets are drawn from; null until every source has loaded once.

@ProviderFor(homeWidgetInputs)
final homeWidgetInputsProvider = HomeWidgetInputsProvider._();

/// What the home-screen widgets are drawn from; null until every source has loaded once.

final class HomeWidgetInputsProvider
    extends $FunctionalProvider<HomeWidgetInputs?, HomeWidgetInputs?, HomeWidgetInputs?>
    with $Provider<HomeWidgetInputs?> {
  /// What the home-screen widgets are drawn from; null until every source has loaded once.
  HomeWidgetInputsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeWidgetInputsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeWidgetInputsHash();

  @$internal
  @override
  $ProviderElement<HomeWidgetInputs?> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  HomeWidgetInputs? create(Ref ref) {
    return homeWidgetInputs(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeWidgetInputs? value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<HomeWidgetInputs?>(value));
  }
}

String _$homeWidgetInputsHash() => r'8567bc2da92ffb5ec3a53d64a8c359049ef655e4';
