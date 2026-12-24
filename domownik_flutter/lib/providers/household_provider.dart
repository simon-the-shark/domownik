import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_database/serverpod_database.dart" show Transaction;
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncDatabaseSession;

import "../config/household_config.dart";
import "../core/logger.dart";
import "../core/serverpod_client.dart";
import "../models/household_state.dart";
import "../utils/current_household.dart";
import "../utils/store_changes.dart";
import "../utils/vacant_slot.dart";
import "auth_provider.dart";
import "sync_request_provider.dart";
import "sync_session_provider.dart";
import "sync_status_provider.dart";

part "household_provider.g.dart";

/// Leaving the household or deleting the account was refused, because this phone may still hold changes the others
/// don't have.
class NotSyncedException implements Exception {
  const NotSyncedException();

  @override
  String toString() => "NotSyncedException: leaving needs a finished sync";
}

/// The household and its members from the local database; updates when either table changes (also from sync).
///
/// An empty local database doesn't mean "no household" yet: on a new phone (or after reinstalling) the household of an
/// existing account only arrives with the first sync round. Until a round has finished, no household stays loading,
/// so the router doesn't send the person to onboarding to found a second one. The same goes for a household without the
/// signed-in person in it: their row may still be on its way.
@Riverpod(keepAlive: true)
Stream<HouseholdState> householdState(Ref ref) async* {
  final userId = ref.watch(authProvider.select((auth) => auth?.authUserId));
  if (userId == null) throw const SignedOutException();
  final session = await ref.watch(syncSessionProvider.future);
  var synced = false;
  yield* Household.db
      .watch(session, orderBy: (t) => t.createdAt, alsoTriggerOnTables: [Member.t, HouseholdRatio.t])
      .asyncMap((households) async {
        var household = households.firstOrNull;
        Future<HouseholdState> read() async => HouseholdState.of(
          userId: userId,
          household: household,
          all: await Member.db.find(session, orderBy: (t) => t.joinedAt),
          ratios: await HouseholdRatio.db.find(session),
        );
        var state = await read();
        if (!state.joined && !synced) {
          await _firstSyncRound(ref);
          household = await currentHousehold(session);
          state = await read();
        }
        synced = true;
        return state;
      });
}

extension SettledHouseholdX on AsyncValue<HouseholdState> {
  /// The state of the signed-in account, or null while it is loading. Riverpod keeps the previous account's value
  /// while the next one loads, so right after signing in [value] may still say "no household" about someone else.
  HouseholdState? get settled => switch (this) {
    AsyncData(:final value, isLoading: false) => value,
    _ => null,
  };
}

/// Completes once [householdStateProvider] shows a household with the signed-in person in it. Onboarding waits for it
/// before leaving, so the router doesn't see "no household" for a moment and send the person back.
Future<void> householdReady(Ref ref) async {
  final ready = Completer<void>();
  final subscription = ref.listen(householdStateProvider, (_, next) {
    if ((next.settled?.joined ?? false) && !ready.isCompleted) ready.complete();
  }, fireImmediately: true);
  try {
    await ready.future;
  } finally {
    subscription.close();
  }
}

/// Completes once the sync engine reports a finished round. The session provider reports `pending` before it returns
/// the session, so a `synced` left over from another account doesn't count.
Future<void> _firstSyncRound(Ref ref) async {
  if (ref.read(syncStatusProvider) == SyncStatus.synced) return;
  final done = Completer<void>();
  final subscription = ref.listen(syncStatusProvider, (_, next) {
    if (next == SyncStatus.synced && !done.isCompleted) done.complete();
  });
  try {
    await done.future;
  } finally {
    subscription.close();
  }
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
  final household = await currentHousehold(session);
  return session.db.transactionForUser(
    userId,
    (transaction) => action(session, transaction),
    spaceId: household?.spaceUuid,
  );
}

/// The household's shared space, which server calls take, or null before onboarding.
Future<UuidValue?> householdSpace(Ref ref) async {
  final session = await ref.read(syncSessionProvider.future);
  return (await currentHousehold(session))?.spaceUuid;
}

/// The same space for a provider that has to start over when another account signs in or the household changes.
UuidValue? watchHouseholdSpace(Ref ref) =>
    ref.watch(householdStateProvider.select((state) => state.value?.household?.spaceUuid));

/// [householdSpace] where a screen only shows up with a household.
Future<UuidValue> requireHouseholdSpace(Ref ref) async =>
    await householdSpace(ref) ?? (throw StateError("The household has no shared space yet"));

/// Household-wide actions for screens and other repositories.
@Riverpod(keepAlive: true)
class HouseholdActions extends _$HouseholdActions {
  @override
  void build() {}

  /// Sets the ratio a new household starts with (person A's share in basis points). Later changes apply from a month
  /// on: `RatioWriter` of the expenses.
  Future<void> setFirstRatio(int ratioA) => writeInHousehold(ref, (session, transaction) async {
    final household = await currentHousehold(session, transaction: transaction);
    if (household == null) return;
    await household.copyWith(ratioA: ratioA).storeChanges(session, since: household, transaction: transaction);
  });

  /// Renames the household; everyone gets the new name on sync.
  Future<void> rename(String name) => writeInHousehold(ref, (session, transaction) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final household = await currentHousehold(session, transaction: transaction);
    if (household == null || household.name == trimmed) return;
    await household.copyWith(name: trimmed).storeChanges(session, since: household, transaction: transaction);
  });

  /// A fresh invitation code for the household's shared space (server call, valid for 7 days).
  Future<String> createInvite() async {
    final space = await requireHouseholdSpace(ref);
    return ref.read(serverpodClientProvider).household.createInvite(space);
  }

  /// Takes [member] out of the household, as if they had left (server call). They disappear with the next sync.
  Future<void> removeMember(Member member) async {
    final space = await requireHouseholdSpace(ref);
    await ref.read(serverpodClientProvider).household.removeMember(space, member.userId);
    ref.read(syncRequestsProvider.notifier).syncNow();
  }

  /// Gives [member] the side of the settlement left by someone who is gone. Changes nothing when it is taken by now.
  ///
  /// What they paid so far counted like money of the joint account, and becomes that: with a side it would change the
  /// balance of months already settled.
  Future<void> settleWith(Member member) => writeInHousehold(ref, (session, transaction) async {
    final slot = vacantSlot(await Member.db.find(session, transaction: transaction));
    final stored = await Member.db.findById(session, member.id!, transaction: transaction);
    if (slot == null || stored == null || stored.leftAt != null) return;
    final paid = await Expense.db.find(session, where: (t) => t.payerId.equals(member.id), transaction: transaction);
    for (final expense in paid) {
      await (expense.copyWith()..payerId = null).storeChanges(session, since: expense, transaction: transaction);
    }
    await stored.copyWith(slot: slot).storeChanges(session, since: stored, transaction: transaction);
  });

  /// Takes the signed-in person out of the household (server call). What they wrote stays with the others. The next
  /// sync hides the household on this phone, and the router goes to onboarding.
  ///
  /// Needs a finished sync ([NotSyncedException] otherwise): once out, this phone can't send its last changes anymore.
  Future<void> leave() async {
    if (ref.read(syncStatusProvider) != SyncStatus.synced) throw const NotSyncedException();
    final session = await ref.read(syncSessionProvider.future);
    final space = await requireHouseholdSpace(ref);
    await ref.read(serverpodClientProvider).household.leave(space);
    appLogger.info("Leave: the server let the person go");
    // Reconnecting brings the new list of spaces at once.
    ref.read(syncRequestsProvider.notifier).syncNow();
    try {
      await Household.db
          .watch(session, where: (t) => t.spaceUuid.equals(space))
          .firstWhere((households) => households.isEmpty)
          .timeout(HouseholdConfig.leaveSyncTimeout);
    } on TimeoutException {
      appLogger.warning("Leave: the household is still on this phone; it goes with the next sync");
    }
  }
}

/// The [Member] ids of the people who left the household.
Future<Set<UuidValue>> departedMemberIds(OfflineSyncDatabaseSession session) async => {
  for (final member in await Member.db.find(session, where: (t) => t.leftAt.notEquals(null))) ?member.id,
};

/// The signed-in person's [Member] id (who added, checked or paid), or null before onboarding.
/// Reads the database directly for the same reason as [writeInHousehold].
Future<UuidValue?> myMemberId(Ref ref, OfflineSyncDatabaseSession session, {required Transaction transaction}) async {
  final userId = ref.read(authProvider)?.authUserId;
  if (userId == null) return null;
  final member = await Member.db.findFirstRow(session, where: (t) => t.userId.equals(userId), transaction: transaction);
  return member?.id;
}
