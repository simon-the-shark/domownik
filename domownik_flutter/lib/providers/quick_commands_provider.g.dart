// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quick_commands_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Commands left by home-screen widgets, Siri and Google Assistant while the app was closed ("Dodaj mleko do listy",
/// a row ticked off on the widget). Applied to the local database when the app starts or comes back; sync then takes
/// them to the other phone.

@ProviderFor(QuickCommands)
final quickCommandsProvider = QuickCommandsProvider._();

/// Commands left by home-screen widgets, Siri and Google Assistant while the app was closed ("Dodaj mleko do listy",
/// a row ticked off on the widget). Applied to the local database when the app starts or comes back; sync then takes
/// them to the other phone.
final class QuickCommandsProvider extends $NotifierProvider<QuickCommands, void> {
  /// Commands left by home-screen widgets, Siri and Google Assistant while the app was closed ("Dodaj mleko do listy",
  /// a row ticked off on the widget). Applied to the local database when the app starts or comes back; sync then takes
  /// them to the other phone.
  QuickCommandsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'quickCommandsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$quickCommandsHash();

  @$internal
  @override
  QuickCommands create() => QuickCommands();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<void>(value));
  }
}

String _$quickCommandsHash() => r'838c2bec6bf08c7322b50e1fcaaf278b7d9fcd8b';

/// Commands left by home-screen widgets, Siri and Google Assistant while the app was closed ("Dodaj mleko do listy",
/// a row ticked off on the widget). Applied to the local database when the app starts or comes back; sync then takes
/// them to the other phone.

abstract class _$QuickCommands extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
