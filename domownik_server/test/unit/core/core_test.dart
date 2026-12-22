import "package:domownik_server/src/core/days.dart";
import "package:domownik_server/src/core/household_access.dart";
import "package:domownik_server/src/core/recent_cache.dart";
import "package:domownik_server/src/core/store_changes.dart";
import "package:domownik_server/src/generated/protocol.dart";
import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";
import "package:test/test.dart";

void main() {
  final now = DateTime.utc(2026, 12, 20, 12);

  test("dayKey pads the month and the day", () => expect(dayKey(DateTime.utc(2026, 1, 5)), "2026-01-05"));

  group("RecentCache", () {
    test("forgets an answer after keepFor", () {
      final cache = RecentCache<String>(maxEntries: 5, keepFor: const Duration(hours: 1))..put("a", "1", now);
      expect(cache.get("a", now.add(const Duration(minutes: 59))), "1");
      expect(cache.get("a", now.add(const Duration(hours: 1))), isNull);
    });

    test("pushes out the oldest answer when full", () {
      final cache = RecentCache<String>(maxEntries: 2)
        ..put("a", "1", now)
        ..put("b", "2", now)
        ..put("a", "3", now)
        ..put("c", "4", now);
      expect(
        [
          for (final key in ["a", "b", "c"]) cache.get(key, now),
        ],
        ["3", null, "4"],
      );
    });
  });

  test("changedColumns names only what differs, not what the sync engine keeps", () {
    final stored = ApartmentEntry(
      id: const Uuid().v7obj(),
      spaceId: 3,
      kind: ApartmentEntryKind.charge,
      month: DateTime.utc(2026, 12),
      title: "Woda",
      amount: -5000,
      note: "zaliczka",
      key: "2026-12|charge|0",
    );
    final read = ApartmentEntry(
      id: stored.id,
      kind: stored.kind,
      month: stored.month,
      title: "Woda",
      amount: -6000,
      key: stored.key,
    );
    expect(read.changedColumns(stored), {"amount", "note"});
    expect(stored.copyWith().changedColumns(stored), isEmpty);
  });

  test("pickWriter prefers the given person, then anyone who can write", () {
    final (a, b, reader) = (const Uuid().v4obj(), const Uuid().v4obj(), const Uuid().v4obj());
    final members = {
      reader: OfflineSyncSpaceRole.readOnly,
      a: OfflineSyncSpaceRole.readWrite,
      b: OfflineSyncSpaceRole.readWrite,
    };
    expect(pickWriter(members, preferred: b), b);
    expect(pickWriter(members, preferred: reader), a);
    expect(pickWriter({reader: OfflineSyncSpaceRole.readOnly}, preferred: reader), isNull);
  });
}
