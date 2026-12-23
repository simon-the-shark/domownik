import "package:clock/clock.dart";
import "package:domownik/core/assistant.dart";
import "package:domownik/core/notifications.dart";
import "package:domownik/core/serverpod_client.dart";
import "package:domownik/models/household_state.dart";
import "package:domownik/providers/assistant_provider.dart";
import "package:domownik/providers/auth_provider.dart";
import "package:domownik/providers/household_provider.dart";
import "package:domownik/providers/member_photo_provider.dart";
import "package:domownik/providers/sync_session_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:hooks_riverpod/misc.dart" show Override;
import "package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart" show AuthSuccess;
import "package:serverpod_offline_sync_client/serverpod_offline_sync_client.dart" show OfflineSyncDatabaseSession, Uuid;

import "create_container.dart";
import "fake_notifications.dart";
import "local_session.dart";

class FakeAuth extends Auth {
  FakeAuth(this.userId);

  final UuidValue? userId;

  @override
  AuthSuccess? build() {
    final userId = this.userId;
    return userId == null
        ? null
        : AuthSuccess(authStrategy: "jwt", token: "test", authUserId: userId, scopeNames: const {});
  }
}

final _now = DateTime.utc(2026, 12, 3, 9);

/// The test household: Szymon (A, the signed-in user) and Ola (B), ratio 60/40.
HouseholdState fixtureHouseholdState({bool withHousehold = true}) {
  final userId = UuidValue.fromString("01900000-0000-7000-8000-000000000001");
  if (!withHousehold) return HouseholdState(userId: userId);
  return HouseholdState(
    userId: userId,
    household: Household(
      id: UuidValue.fromString("01900000-0000-7000-8000-0000000000aa"),
      name: "Dom",
      createdAt: _now,
      ratioA: 6000,
    ),
    members: [
      Member(
        id: UuidValue.fromString("01900000-0000-7000-8000-0000000000a1"),
        userId: userId,
        name: "Szymon",
        slot: MemberSlot.a,
        joinedAt: _now,
      ),
      Member(
        id: UuidValue.fromString("01900000-0000-7000-8000-0000000000b1"),
        userId: UuidValue.fromString("01900000-0000-7000-8000-000000000002"),
        name: "Ola",
        slot: MemberSlot.b,
        joinedAt: _now,
      ),
    ].lock,
  );
}

/// Overrides for widget tests: no database, a fixed household state. Feature repositories are overridden on top.
List<Override> widgetTestOverrides({
  bool signedIn = true,
  bool withHousehold = true,
  FakeNotifications? notifications,
  Assistant? assistant,
  Auth Function()? auth,
  Stream<HouseholdState> Function(Ref ref)? household,
}) {
  final state = fixtureHouseholdState(withHousehold: withHousehold);
  final client = Client("http://localhost:0/");
  addTearDown(client.close);
  return [
    serverpodClientProvider.overrideWithValue(client),
    authProvider.overrideWith(auth ?? () => FakeAuth(signedIn ? state.userId : null)),
    householdStateProvider.overrideWith(household ?? (ref) => Stream.value(state)),
    memberPhotosProvider.overrideWith((ref) => Stream.value(const IMapConst({}))),
    appNotificationsProvider.overrideWithValue(notifications ?? FakeNotifications()),
    assistantProvider.overrideWith((ref) => Future.syncValue(assistant)),
  ];
}

/// A signed-in user with a real local database, for repository tests (plain `test`, not `testWidgets`: the
/// database does real I/O, which fake async never completes). With `withHousehold`, Szymon (A, current user) and
/// Ola (B) are seeded.
class FakeHousehold {
  FakeHousehold._(this.session, this.userId, this.overrides);

  final OfflineSyncDatabaseSession session;
  final UuidValue userId;
  final List<Override> overrides;
  late final Member me;
  late final Member partner;

  static Future<FakeHousehold> create({bool withHousehold = true}) async {
    final userId = const Uuid().v7obj();
    final session = await createLocalSession(userId);
    final fake = FakeHousehold._(session, userId, [
      authProvider.overrideWith(() => FakeAuth(userId)),
      syncSessionProvider.overrideWith((ref) => Future.syncValue(session)),
    ]);
    if (withHousehold) {
      final now = clock.now().toUtc();
      await Household.db.insertRow(session, Household(name: "Dom", createdAt: now, ratioA: 6000));
      fake
        ..me = await Member.db.insertRow(
          session,
          Member(userId: userId, name: "Szymon", slot: MemberSlot.a, joinedAt: now),
        )
        ..partner = await Member.db.insertRow(
          session,
          Member(userId: const Uuid().v7obj(), name: "Ola", slot: MemberSlot.b, joinedAt: now),
        );
    }
    return fake;
  }

  ProviderContainer container() => createContainer(overrides: overrides);
}
