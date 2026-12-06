// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notifications.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appNotifications)
final appNotificationsProvider = AppNotificationsProvider._();

final class AppNotificationsProvider extends $FunctionalProvider<AppNotifications, AppNotifications, AppNotifications>
    with $Provider<AppNotifications> {
  AppNotificationsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appNotificationsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appNotificationsHash();

  @$internal
  @override
  $ProviderElement<AppNotifications> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  AppNotifications create(Ref ref) {
    return appNotifications(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppNotifications value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<AppNotifications>(value));
  }
}

String _$appNotificationsHash() => r'26e1f6476ff96e15a6c1e4982e0e1b1c26196000';
