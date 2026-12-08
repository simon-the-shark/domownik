import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncClientExtension;
import "package:shared_preferences/shared_preferences.dart";

import "../../../config/household_config.dart";
import "../../../core/serverpod_client.dart";
import "../../../providers/auth_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/sync_session_provider.dart";

part "onboarding_repository.g.dart";

/// Creating or joining a household needs the server once (the shared space lives there); everything after is local.
@Riverpod(keepAlive: true)
class OnboardingRepository extends _$OnboardingRepository {
  @override
  void build() {}

  /// Creates the shared space, then the household and you as person A inside it. A retry after a failure reuses the
  /// space the first attempt created (kept on this phone until the household is written).
  Future<void> createHousehold({required String name, required String myName}) async {
    final client = ref.read(serverpodClientProvider);
    final session = await ref.read(syncSessionProvider.future);
    final userId = ref.read(authProvider)!.authUserId;
    final prefs = await SharedPreferences.getInstance();
    final pendingKey = "${HouseholdConfig.pendingSpaceKey}${userId.uuid}";

    final existing = await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt);
    if (existing?.spaceUuid != null) return;
    final kept = prefs.getString(pendingKey);
    final space = kept == null ? await client.household.createSpace() : UuidValue.fromString(kept);
    await prefs.setString(pendingKey, space.uuid);
    // The local database learns about the new space on the next sync round.
    await client.offlineSync.syncOnce(session);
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

  /// Joins with the code from the other person and adds you as person B.
  Future<void> join({required String code, required String myName}) async {
    final client = ref.read(serverpodClientProvider);
    final session = await ref.read(syncSessionProvider.future);
    final userId = ref.read(authProvider)!.authUserId;

    final space = await client.household.joinWithCode(code);
    await client.offlineSync.syncOnce(session);
    // A retry after the member was written already.
    if (await Member.db.findFirstRow(session, where: (t) => t.userId.equals(userId)) != null) return;
    await session.db.transactionForUser(userId, spaceId: space, (transaction) async {
      await Member.db.insertRow(
        session,
        Member(userId: userId, name: myName.trim(), slot: MemberSlot.b, joinedAt: clock.now().toUtc()),
        transaction: transaction,
      );
    });
  }

  Future<String> createInvite() => ref.read(householdActionsProvider.notifier).createInvite();

  Future<void> setRatio(int ratioA) => ref.read(householdActionsProvider.notifier).updateRatio(ratioA);
}
