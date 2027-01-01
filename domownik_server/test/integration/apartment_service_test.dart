import "dart:convert";

import "package:domownik_server/src/apartment/apartment_service.dart";
import "package:domownik_server/src/apartment/tomojdom_api.dart";
import "package:domownik_server/src/generated/protocol.dart";
import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";
import "package:test/test.dart";

import "../testing/founding.dart";
import "test_tools/serverpod_test_tools.dart";

String _jwt(Map<String, Object?> claims) =>
    "e30.${base64Url.encode(utf8.encode(jsonEncode(claims))).replaceAll("=", "")}.sig";

/// A manager's server that ends the old token when it issues a new one, and answers data calls with [dataStatus].
class _RotatingTomojdom {
  _RotatingTomojdom(this.valid);

  String valid;
  var dataStatus = 401;
  var dataCookies = const <String, String>{};
  var issued = 0;

  String issue({bool temporary = false}) => valid = _jwt({
    "url": "https://taurus.tomojdom.pl",
    "ttl": "60",
    "fingerprint": ?(temporary ? null : "f"),
    "n": issued++,
  });

  Future<TomojdomResponse> send(Uri url, Map<String, String> headers, String body) async {
    if (headers["authorization"] != "Bearer $valid") return (status: 401, body: "", cookies: const <String, String>{});
    if (url.pathSegments.last == "Token") return (status: 200, body: jsonEncode(issue()), cookies: {"fp": "new"});
    return (status: dataStatus, body: "", cookies: dataCookies);
  }
}

void main() {
  letAnyoneFound();

  withServerpod("Given the ToMojDom poller", (sessionBuilder, endpoints) {
    Future<TomojdomAccount> connected(String token, {required Duration left, DateTime? lastSyncedAt}) {
      final now = DateTime.now().toUtc();
      return TomojdomAccount.db.insertRow(
        sessionBuilder.build(),
        TomojdomAccount(
          spaceUuid: const Uuid().v4obj(),
          userNumber: 123456,
          token: token,
          cookies: "fp=old",
          expiresAt: now.add(left),
          communityId: 7,
          communityName: "Wspólnota",
          ownerUserId: const Uuid().v4obj(),
          lastSyncedAt: lastSyncedAt,
          updatedAt: now,
        ),
      );
    }

    test("a token renewed during a sync that then fails is kept, not replaced by the ended one", () async {
      final portal = _RotatingTomojdom("");
      final account = await connected(portal.issue(), left: const Duration(minutes: 5));
      final service = ApartmentService(api: TomojdomApi(transport: portal.send));

      await service.tick(sessionBuilder.build());

      final stored = (await TomojdomAccount.db.findById(sessionBuilder.build(), account.id!))!;
      expect(stored.token, portal.valid, reason: "the old token no longer works on the portal");
      expect(stored.cookies, "fp=new");
      expect(stored.lastError, ApartmentError.sessionExpired.name);
    });

    test("a cookie the portal changed is kept though the sync then fails", () async {
      final portal = _RotatingTomojdom("")
        ..dataStatus = 500
        ..dataCookies = {"fp": "newest"};
      final account = await connected(portal.issue(), left: const Duration(minutes: 50));
      final service = ApartmentService(api: TomojdomApi(transport: portal.send));

      await service.tick(sessionBuilder.build());

      final stored = (await TomojdomAccount.db.findById(sessionBuilder.build(), account.id!))!;
      expect(stored.token, account.token);
      expect(stored.cookies, "fp=newest");
      expect(stored.lastError, ApartmentError.unreachable.name);
    });

    test("the temporary token of a sign-in is swapped at the first pass", () async {
      final portal = _RotatingTomojdom("");
      final account = await connected(
        portal.issue(temporary: true),
        left: const Duration(minutes: 60),
        lastSyncedAt: DateTime.now().toUtc(),
      );
      final service = ApartmentService(api: TomojdomApi(transport: portal.send));

      await service.tick(sessionBuilder.build());

      final stored = (await TomojdomAccount.db.findById(sessionBuilder.build(), account.id!))!;
      expect(stored.token, isNot(account.token));
      expect(ApartmentService.storedToken(stored).isTemporary, isFalse);
      expect(stored.lastError, isNull);
    });

    test("the communities to pick from stay known between calls", () async {
      final user = const Uuid().v4obj();
      final as = sessionBuilder.copyWith(authentication: AuthenticationOverride.authenticationInfo(user.uuid, {}));
      final session = sessionBuilder.build();
      session.serverpod.initializeOfflineSync(syncTables: syncTables);
      final space = await endpoints.household.createSpace(as);
      final account = await connected(_jwt({"url": "https://taurus.tomojdom.pl"}), left: const Duration(hours: 1));
      await TomojdomAccount.db.updateRow(session, account.copyWith(spaceUuid: space));
      ApartmentService.rememberCommunities(space, const [
        (id: 7, name: "Słoneczna", currentYear: null, firstYear: null),
        (id: 8, name: "Garaże", currentYear: null, firstYear: null),
      ]);

      final status = await endpoints.apartment.status(as, space);

      expect(status.communities.map((c) => c.name), ["Słoneczna", "Garaże"]);
    });
  });
}
