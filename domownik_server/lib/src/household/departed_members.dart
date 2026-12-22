import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../generated/protocol.dart";

/// Marks everyone who no longer has access to the household [space], but is still listed in it, as gone
/// ([Member.leftAt]), so the others stop seeing them. Returns how many were marked.
///
/// Written through the sync engine as one of the people who stayed: a plain SQL update would change the server's row,
/// but never reach the phones. With nobody left there is no one to tell, so nothing is written.
Future<int> markDeparted(Session session, UuidValue space) async {
  final spaces = session.offlineSync.spaces;
  final writer = (await spaces.members(space)).entries
      .where((member) => member.value == OfflineSyncSpaceRole.readWrite)
      .firstOrNull
      ?.key;
  if (writer == null) return 0;
  return session.db.transactionForUser(writer, (transaction) async {
    final present = await spaces.members(space, transaction: transaction);
    final listed = await Member.db.find(
      session,
      // The writer may be in other households, too; reads cover all of them.
      where: (t) => t.leftAt.equals(null) & t.spaceEquals(space),
      transaction: transaction,
    );
    final now = DateTime.now().toUtc();
    final departed = [
      for (final member in listed)
        if (!present.containsKey(member.userId)) member.copyWith(leftAt: now),
    ];
    if (departed.isNotEmpty) await Member.db.update(session, departed, transaction: transaction);
    return departed.length;
  }, spaceId: space);
}

/// [markDeparted] for every household. Runs when the server starts, right after the migrations: it marks the people who
/// left before `leftAt` existed, and anyone whose mark was lost to an error while leaving.
Future<void> markAllDeparted(Session session) async {
  final households = await Household.db.find(session, where: (t) => t.spaceUuid.notEquals(null));
  for (final space in {for (final household in households) household.spaceUuid!}) {
    try {
      final marked = await markDeparted(session, space);
      if (marked > 0) session.log("Household: marked $marked departed member(s)");
    } on Exception catch (error, stackTrace) {
      session.log(
        "Household: marking departed members failed",
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
    }
  }
}
