import "dart:typed_data";

import "package:domownik_server/src/ai/assistant_endpoint.dart";
import "package:domownik_server/src/generated/protocol.dart";
import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";
import "package:test/test.dart";

import "../testing/founding.dart";
import "../unit/fake_ai_model.dart";
import "test_tools/serverpod_test_tools.dart";

void main() {
  letAnyoneFound();

  withServerpod("Given the assistant endpoint", (sessionBuilder, endpoints) {
    final photo = ByteData.sublistView(Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]));

    TestSessionBuilder as(UuidValue user) =>
        sessionBuilder.copyWith(authentication: AuthenticationOverride.authenticationInfo(user.uuid, {}));

    Matcher refuses(AssistantError reason) =>
        throwsA(isA<AssistantException>().having((e) => e.reason, "reason", reason));

    setUpAll(() => sessionBuilder.build().serverpod.initializeOfflineSync(syncTables: syncTables));
    tearDown(() => AssistantEndpoint.model = null);

    test("reads a photo for a member of the household", () async {
      final user = const Uuid().v4obj();
      final space = await endpoints.household.createSpace(as(user));
      AssistantEndpoint.model = FakeAiModel({"store": "Lidl", "total": 12.5});
      final receipt = await endpoints.assistant.receipt(as(user), space, photo);
      expect((receipt.store, receipt.total), ("Lidl", 1250));
    });

    test("refuses strangers, a server without a key, files that aren't photos and too many questions", () async {
      final user = const Uuid().v4obj();
      final space = await endpoints.household.createSpace(as(user));
      await expectLater(endpoints.assistant.receipt(as(user), space, photo), refuses(AssistantError.notConfigured));

      AssistantEndpoint.model = FakeAiModel({"kind": "receipt"});
      await expectLater(
        endpoints.assistant.photoKind(as(const Uuid().v4obj()), space, photo),
        refuses(AssistantError.notMember),
      );
      await expectLater(endpoints.assistant.photoKind(as(user), space, ByteData(10)), refuses(AssistantError.badPhoto));
      for (var i = 1; i < AssistantEndpoint.dailyLimit; i++) {
        await endpoints.assistant.photoKind(as(user), space, photo);
      }
      await expectLater(endpoints.assistant.photoKind(as(user), space, photo), refuses(AssistantError.limit));
    });

    test("packing rules: a prompt made huge through its tags is refused", () async {
      final user = const Uuid().v4obj();
      final space = await endpoints.household.createSpace(as(user));
      AssistantEndpoint.model = FakeAiModel({"proposals": const <Object?>[]});
      Future<void> ask(List<String> tags) =>
          endpoints.assistant.packingRules(as(user), space, "Weź kurtki", const [], tags, const []);
      final huge = "x" * 60000;
      await expectLater(ask([huge]), refuses(AssistantError.failed));
      await expectLater(ask(List.filled(60000, "")), refuses(AssistantError.failed));
      await ask(["Góry", "Morze"]);
    });

    test("a model that fails or answers nothing is a failure, not a crash", () async {
      final user = const Uuid().v4obj();
      final space = await endpoints.household.createSpace(as(user));
      for (final model in [FakeAiModel(null), FakeAiModel(null, fails: true)]) {
        AssistantEndpoint.model = model;
        await expectLater(endpoints.assistant.document(as(user), space, photo), refuses(AssistantError.failed));
      }
    });
  });
}
