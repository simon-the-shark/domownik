// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// App-wide user preferences. The locale is changed only through [setLocale].

@ProviderFor(SettingsNotifier)
final settingsProvider = SettingsNotifierProvider._();

/// App-wide user preferences. The locale is changed only through [setLocale].
final class SettingsNotifierProvider extends $NotifierProvider<SettingsNotifier, Settings> {
  /// App-wide user preferences. The locale is changed only through [setLocale].
  SettingsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'settingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$settingsNotifierHash();

  @$internal
  @override
  SettingsNotifier create() => SettingsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Settings value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<Settings>(value));
  }
}

String _$settingsNotifierHash() => r'ec169be4ffa863f09c0d2eeaa4ea1f04d46170e9';

/// App-wide user preferences. The locale is changed only through [setLocale].

abstract class _$SettingsNotifier extends $Notifier<Settings> {
  Settings build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Settings, Settings>;
    final element = ref.element as $ClassProviderElement<AnyNotifier<Settings, Settings>, Settings, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
