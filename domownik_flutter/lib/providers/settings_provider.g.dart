// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The settings [loadStoredSettings] read; overridden in bootstrap, defaults in tests.

@ProviderFor(storedSettings)
final storedSettingsProvider = StoredSettingsProvider._();

/// The settings [loadStoredSettings] read; overridden in bootstrap, defaults in tests.

final class StoredSettingsProvider extends $FunctionalProvider<Settings, Settings, Settings> with $Provider<Settings> {
  /// The settings [loadStoredSettings] read; overridden in bootstrap, defaults in tests.
  StoredSettingsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'storedSettingsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$storedSettingsHash();

  @$internal
  @override
  $ProviderElement<Settings> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  Settings create(Ref ref) {
    return storedSettings(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Settings value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<Settings>(value));
  }
}

String _$storedSettingsHash() => r'd58797602001a0866ce74a64a4488a51badb3e44';

/// App-wide user preferences, kept on this phone. The locale is changed only through [setLocale].

@ProviderFor(SettingsNotifier)
final settingsProvider = SettingsNotifierProvider._();

/// App-wide user preferences, kept on this phone. The locale is changed only through [setLocale].
final class SettingsNotifierProvider extends $NotifierProvider<SettingsNotifier, Settings> {
  /// App-wide user preferences, kept on this phone. The locale is changed only through [setLocale].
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

String _$settingsNotifierHash() => r'2051229a07827ce87933d0e9d44365e53c35d442';

/// App-wide user preferences, kept on this phone. The locale is changed only through [setLocale].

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
