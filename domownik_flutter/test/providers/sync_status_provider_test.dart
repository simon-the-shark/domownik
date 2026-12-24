import "package:domownik/providers/sync_status_provider.dart";
import "package:flutter_test/flutter_test.dart";
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart"
    show OfflineSyncTablesHashMismatchException;

import "../testing/create_container.dart";

void main() {
  test("a server with other tables is told apart from being offline", () {
    const mismatch = OfflineSyncTablesHashMismatchException(received: "a", expected: "b");
    expect(syncStatusAfter(mismatch), SyncStatus.outdated);
    expect(syncStatusAfter(Exception("no route to host")), SyncStatus.offline);
    expect(syncStatusAfter(null), SyncStatus.offline);
  });

  test("starts offline until the sync engine reports", () {
    final container = createContainer();

    expect(container.read(syncStatusProvider), SyncStatus.offline);
  });

  test("report updates the status", () {
    final container = createContainer();

    container.read(syncStatusProvider.notifier).report(SyncStatus.synced);

    expect(container.read(syncStatusProvider), SyncStatus.synced);
  });
}
