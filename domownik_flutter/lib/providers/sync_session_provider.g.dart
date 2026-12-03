// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sync_session_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The local SQLite database, wrapped by the offline sync engine. All reads and writes go here.
///
/// Opened once a user is signed in; continuous sync runs in the background and reconnects after
/// [SyncConfig.retryDelay] whenever the stream ends. Closed (after cancelling sync) on sign-out.

@ProviderFor(syncSession)
final syncSessionProvider = SyncSessionProvider._();

/// The local SQLite database, wrapped by the offline sync engine. All reads and writes go here.
///
/// Opened once a user is signed in; continuous sync runs in the background and reconnects after
/// [SyncConfig.retryDelay] whenever the stream ends. Closed (after cancelling sync) on sign-out.

final class SyncSessionProvider
    extends
        $FunctionalProvider<
          AsyncValue<OfflineSyncDatabaseSession>,
          OfflineSyncDatabaseSession,
          FutureOr<OfflineSyncDatabaseSession>
        >
    with $FutureModifier<OfflineSyncDatabaseSession>, $FutureProvider<OfflineSyncDatabaseSession> {
  /// The local SQLite database, wrapped by the offline sync engine. All reads and writes go here.
  ///
  /// Opened once a user is signed in; continuous sync runs in the background and reconnects after
  /// [SyncConfig.retryDelay] whenever the stream ends. Closed (after cancelling sync) on sign-out.
  SyncSessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncSessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncSessionHash();

  @$internal
  @override
  $FutureProviderElement<OfflineSyncDatabaseSession> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<OfflineSyncDatabaseSession> create(Ref ref) {
    return syncSession(ref);
  }
}

String _$syncSessionHash() => r'b6a30b512e72c1057e2636e13131ac31f95784d3';
