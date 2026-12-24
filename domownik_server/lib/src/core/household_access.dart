import "package:serverpod/serverpod.dart";
import "package:serverpod_auth_idp_server/core.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

/// The signed-in person, who has to be in the household [space]: otherwise what [refuse] gives is thrown (each
/// endpoint has its own exception for the app). Every endpoint method that takes a space starts with this.
///
/// Everyone also has a personal space (their own user id), which is no household: with it, anyone with a Google account
/// could use what the server pays for, without ever being invited.
Future<UuidValue> requireMember(Session session, UuidValue space, {required Exception Function() refuse}) async {
  final user = session.authenticated!.authUserId;
  final role = space == user ? null : await session.offlineSync.spaces.roleOf(user: user, space: space);
  if (role != OfflineSyncSpaceRole.readWrite) throw refuse();
  return user;
}

/// Who the server writes into the household [space] as: [preferred] while they can write there, else another member,
/// or null when nobody is left. Rows written this way go through the sync engine, so they reach the phones.
Future<UuidValue?> householdWriter(Session session, UuidValue space, {UuidValue? preferred}) async =>
    pickWriter(await session.offlineSync.spaces.members(space), preferred: preferred);

/// [householdWriter] from the [members] already read.
UuidValue? pickWriter(Map<UuidValue, OfflineSyncSpaceRole> members, {UuidValue? preferred}) {
  if (preferred != null && members[preferred] == OfflineSyncSpaceRole.readWrite) return preferred;
  return members.entries.where((member) => member.value == OfflineSyncSpaceRole.readWrite).firstOrNull?.key;
}
