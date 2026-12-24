import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart"
    show OfflineSyncTablesHashMismatchException;

part "sync_status_provider.g.dart";

enum SyncStatus {
  synced,
  pending,
  offline,

  /// The server keeps other tables than this version of the app: nothing syncs until one of them is updated.
  outdated,
}

/// The status after a round of sync that ended with [error] (null when the stream just closed).
SyncStatus syncStatusAfter(Object? error) =>
    error is OfflineSyncTablesHashMismatchException ? SyncStatus.outdated : SyncStatus.offline;

/// Background sync state for a subtle indicator. Never block UI on it.
@Riverpod(keepAlive: true)
class SyncStatusNotifier extends _$SyncStatusNotifier {
  @override
  SyncStatus build() => SyncStatus.offline;

  void report(SyncStatus status) => state = status;
}
