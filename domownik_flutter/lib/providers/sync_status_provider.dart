import "package:riverpod_annotation/riverpod_annotation.dart";

part "sync_status_provider.g.dart";

enum SyncStatus { synced, pending, offline }

/// Background sync state for a subtle indicator. Never block UI on it.
@Riverpod(keepAlive: true)
class SyncStatusNotifier extends _$SyncStatusNotifier {
  @override
  SyncStatus build() => SyncStatus.offline;

  void report(SyncStatus status) => state = status;
}
