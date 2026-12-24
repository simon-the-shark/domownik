import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart"
    show OfflineSyncClientExtension, OfflineSyncDatabaseSession;
import "package:shared_preferences/shared_preferences.dart";

import "../../../config/household_config.dart";
import "../../../core/logger.dart";
import "../../../core/serverpod_client.dart";
import "../../../providers/auth_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_request_provider.dart";
import "../../../providers/sync_session_provider.dart";
import "../../../utils/current_household.dart";
import "../../../utils/store_changes.dart";

part "onboarding_repository.g.dart";

/// Creating or joining a household needs the server once (the shared space lives there); everything after is local.
@Riverpod(keepAlive: true)
class OnboardingRepository extends _$OnboardingRepository {
  @override
  void build() {}

  /// Creates the shared space, then the household and you as person A inside it. A retry after a failure reuses the
  /// space the first attempt created (kept on this phone until the household is written). Someone whose account already
  /// has a household gets into that one: founding or joining was cut short, or it was done on another phone.
  Future<void> createHousehold({required String name, required String myName}) async {
    final client = ref.read(serverpodClientProvider);
    final session = await ref.read(syncSessionProvider.future);
    final userId = ref.read(authProvider)!.authUserId;
    final prefs = await SharedPreferences.getInstance();
    final pendingKey = "${HouseholdConfig.pendingSpaceKey}${userId.uuid}";

    final existing = await currentHousehold(session);
    if (existing?.spaceUuid case final space?) {
      await _enter(session, userId: userId, space: space, myName: myName);
      return;
    }
    final kept = prefs.getString(pendingKey);
    final space = kept == null ? await client.household.createSpace() : UuidValue.fromString(kept);
    await prefs.setString(pendingKey, space.uuid);
    // The local database learns about the new space on the next sync round.
    await client.offlineSync.syncOnce(session);
    // The same account founded a household on another phone and it has just arrived: don't found a second one.
    final synced = await currentHousehold(session);
    if (synced?.spaceUuid case final space?) {
      await _enter(session, userId: userId, space: space, myName: myName);
      await prefs.remove(pendingKey);
      return;
    }
    final now = clock.now().toUtc();
    await session.db.transactionForUser(userId, spaceId: space, (transaction) async {
      await Household.db.insertRow(
        session,
        Household(name: name.trim(), createdAt: now, spaceUuid: space, ratioA: HouseholdConfig.defaultRatioA),
        transaction: transaction,
      );
      await Member.db.insertRow(
        session,
        Member(userId: userId, name: myName.trim(), slot: MemberSlot.a, joinedAt: now),
        transaction: transaction,
      );
    });
    await prefs.remove(pendingKey);
  }

  /// Joins with a code from someone in the household. The first to join becomes person B and settles the expenses with
  /// A; everyone after that is a household member outside the settlement. When B has left, the next person to join is
  /// B. Someone who comes back gets their own row again, with what they wrote before.
  Future<void> join({required String code, required String myName}) async {
    final client = ref.read(serverpodClientProvider);
    final session = await ref.read(syncSessionProvider.future);
    final userId = ref.read(authProvider)!.authUserId;

    final space = await client.household.joinWithCode(code);
    appLogger.info("Join: the code was accepted");
    // The background sync brings the household; reconnecting announces the new space at once.
    ref.read(syncRequestsProvider.notifier).syncNow();
    await _joinedHousehold(session, space).timeout(HouseholdConfig.joinSyncTimeout);
    appLogger.info("Join: the household arrived");
    await _enter(session, userId: userId, space: space, myName: myName);
    await householdReady(ref).timeout(HouseholdConfig.joinReadyTimeout);
    appLogger.info("Join: the household is ready");
  }

  /// Makes the signed-in person a member of the household in [space], which is in the local database already. Changes
  /// nothing for someone who is one (a retry after the member was written).
  Future<void> _enter(
    OfflineSyncDatabaseSession session, {
    required UuidValue userId,
    required UuidValue space,
    required String myName,
  }) async {
    final existing = await Member.db.findFirstRow(session, where: (t) => t.userId.equals(userId));
    if (existing == null) {
      await _writeJoinedMember(session, userId: userId, space: space, myName: myName);
      appLogger.info("Join: wrote the new member");
    } else if (existing.leftAt != null) {
      final back = existing.copyWith(name: myName.trim(), joinedAt: clock.now().toUtc(), leftAt: null);
      await session.db.transactionForUser(
        userId,
        spaceId: space,
        (transaction) => back.storeChanges(session, since: existing, transaction: transaction),
      );
      appLogger.info("Join: the member is back");
    }
  }

  /// Completes once the household of [space] is in the local database. Its rows come after the space's grant, so the
  /// member can be written into that space then.
  Future<void> _joinedHousehold(OfflineSyncDatabaseSession session, UuidValue space) async {
    final rows = Household.db.watch(session, where: (t) => t.spaceUuid.equals(space));
    await rows.firstWhere((households) => households.isNotEmpty);
  }

  Future<void> _writeJoinedMember(
    OfflineSyncDatabaseSession session, {
    required UuidValue userId,
    required UuidValue space,
    required String myName,
  }) async {
    // The members came with the sync above. Two people joining at once may both see no B: the household keeps the
    // earlier one as B (HouseholdState.memberBySlot) and treats the other as a member outside the settlement.
    final hasB =
        await Member.db.findFirstRow(session, where: (t) => t.slot.equals(MemberSlot.b) & t.leftAt.equals(null)) !=
        null;
    await session.db.transactionForUser(userId, spaceId: space, (transaction) async {
      await Member.db.insertRow(
        session,
        Member(
          userId: userId,
          name: myName.trim(),
          slot: hasB ? MemberSlot.other : MemberSlot.b,
          joinedAt: clock.now().toUtc(),
        ),
        transaction: transaction,
      );
    });
  }
}
