import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart" show Transaction;
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncDatabaseSession;

import "../core/serverpod_client.dart";
import "../models/household_state.dart";
import "auth_provider.dart";
import "sync_session_provider.dart";

part "household_provider.g.dart";

/// The household and its members from the local database; updates when either table changes (also from sync).
@Riverpod(keepAlive: true)
Stream<HouseholdState> householdState(Ref ref) async* {
  final userId = ref.watch(authProvider.select((auth) => auth?.authUserId));
  if (userId == null) throw const SignedOutException();
  final session = await ref.watch(syncSessionProvider.future);
  yield* Household.db.watch(session, orderBy: (t) => t.createdAt, alsoTriggerOnTables: [Member.t]).asyncMap((
    households,
  ) async {
    final members = await Member.db.find(session, orderBy: (t) => t.joinedAt);
    return HouseholdState(userId: userId, household: households.firstOrNull, members: members.toIList());
  });
}

/// Runs [action] in one local transaction inside the household's shared space, so the other person gets it on sync.
/// Before onboarding (no household yet) it writes to the user's personal space.
Future<R> writeInHousehold<R>(
  Ref ref,
  Future<R> Function(OfflineSyncDatabaseSession session, Transaction transaction) action,
) async {
  final userId = ref.read(authProvider)?.authUserId;
  if (userId == null) throw const SignedOutException();
  final session = await ref.read(syncSessionProvider.future);
  // Read directly: a stream provider without listeners is paused in Riverpod 3.
  final household = await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt);
  return session.db.transactionForUser(
    userId,
    (transaction) => action(session, transaction),
    spaceId: household?.spaceUuid,
  );
}

/// Household-wide actions for screens and other repositories.
@Riverpod(keepAlive: true)
class HouseholdActions extends _$HouseholdActions {
  @override
  void build() {}

  /// Changes the household ratio (person A's share in basis points).
  Future<void> updateRatio(int ratioA) => writeInHousehold(ref, (session, transaction) async {
    final household = await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt, transaction: transaction);
    if (household == null) return;
    await Household.db.updateRow(session, household.copyWith(ratioA: ratioA), transaction: transaction);
  });

  /// Renames the household; everyone gets the new name on sync.
  Future<void> rename(String name) => writeInHousehold(ref, (session, transaction) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final household = await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt, transaction: transaction);
    if (household == null || household.name == trimmed) return;
    await Household.db.updateRow(session, household.copyWith(name: trimmed), transaction: transaction);
  });

  /// A fresh invitation code for the household's shared space (server call, valid for 7 days).
  Future<String> createInvite() async {
    final session = await ref.read(syncSessionProvider.future);
    final household = await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt);
    final space = household?.spaceUuid;
    if (space == null) throw StateError("The household has no shared space yet");
    return ref.read(serverpodClientProvider).household.createInvite(space);
  }
}

/// The signed-in person's [Member] id (who added, checked or paid), or null before onboarding.
/// Reads the database directly for the same reason as [writeInHousehold].
Future<UuidValue?> myMemberId(Ref ref, OfflineSyncDatabaseSession session, {required Transaction transaction}) async {
  final userId = ref.read(authProvider)?.authUserId;
  if (userId == null) return null;
  final member = await Member.db.findFirstRow(session, where: (t) => t.userId.equals(userId), transaction: transaction);
  return member?.id;
}
