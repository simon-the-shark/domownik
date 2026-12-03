// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'serverpod_client.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The configured Serverpod client. Overridden with the real instance in `app/bootstrap.dart`.

@ProviderFor(serverpodClient)
final serverpodClientProvider = ServerpodClientProvider._();

/// The configured Serverpod client. Overridden with the real instance in `app/bootstrap.dart`.

final class ServerpodClientProvider extends $FunctionalProvider<Client, Client, Client> with $Provider<Client> {
  /// The configured Serverpod client. Overridden with the real instance in `app/bootstrap.dart`.
  ServerpodClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'serverpodClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$serverpodClientHash();

  @$internal
  @override
  $ProviderElement<Client> $createElement($ProviderPointer pointer) => $ProviderElement(pointer);

  @override
  Client create(Ref ref) {
    return serverpodClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Client value) {
    return $ProviderOverride(origin: this, providerOverride: $SyncValueProvider<Client>(value));
  }
}

String _$serverpodClientHash() => r'e0d0852beef222f5375c19fa1d4900fc718a8189';
