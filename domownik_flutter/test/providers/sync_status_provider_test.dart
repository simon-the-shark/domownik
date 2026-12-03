import "package:domownik/providers/sync_status_provider.dart";
import "package:flutter_test/flutter_test.dart";

import "../testing/create_container.dart";

void main() {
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
