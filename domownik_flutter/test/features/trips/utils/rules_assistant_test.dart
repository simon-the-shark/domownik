import "package:domownik/features/trips/api/packing_provider.dart";
import "package:domownik/features/trips/models/rule_change.dart";
import "package:domownik/features/trips/utils/packing.dart";
import "package:domownik/features/trips/utils/rules_assistant.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_assistant.dart";

void main() {
  final me = UuidValue.fromString("0193a5c0-0000-7000-8000-000000000001");
  final now = DateTime.utc(2026, 12, 11, 12);
  final skis = PackingRule(
    id: UuidValue.fromString("0193a5c0-0000-7000-8000-0000000000aa"),
    name: "Gogle",
    category: PackingCategory.gear,
    amount: 1,
    tag: "narty",
    memberId: me,
    updatedAt: now,
  );
  final rules = effectiveRules([skis], me, builtInName);
  String keyOf(String name) => "r${rules.indexWhere((rule) => rule.rule.name == name) + 1}";

  RuleProposal proposal(RuleAction action, {String? key, String name = "", int amount = 1}) => RuleProposal(
    action: action,
    rule: ListedRule(key: key, name: name, category: PackingCategory.gear, amount: amount, tag: "narty"),
  );

  Future<RulesProposal> propose(FakeAssistant assistant, {List<RuleChange> previous = const []}) => proposeRuleChanges(
    assistant,
    request: "Na narty kask i dwie pary gogli",
    rules: rules,
    tags: ["narty"],
    memberId: me,
    now: now,
    previous: previous,
  );

  test("sends the rules and the request, and maps adding and changing", () async {
    final assistant = FakeAssistant(
      () => RulesAnswer(
        changes: [
          proposal(RuleAction.add, name: "Kask"),
          proposal(RuleAction.change, key: keyOf("Gogle"), name: "Gogle", amount: 2),
        ],
        reply: "Dodałem kask i drugie gogle.",
      ),
    );
    final answer = await propose(assistant);
    expect(assistant.requests, ["Na narty kask i dwie pary gogli"]);
    final sent = assistant.rules.single.firstWhere((rule) => rule.name == "Gogle");
    expect((sent.key, sent.amount, sent.tag, sent.enabled), (keyOf("Gogle"), 1, "narty", true));
    final [add, change] = answer.changes;
    expect(
      (add.action, add.before, add.after.name, add.after.tag, add.after.memberId),
      (RuleAction.add, null, "Kask", "narty", me),
    );
    expect((change.action, change.after.id, change.after.amount), (RuleAction.change, skis.id, 2));
    expect(answer.reply, "Dodałem kask i drugie gogle.");
  });

  test("a built-in rule is switched off with this person's own row", () async {
    final socks = keyOf(builtInName("socks"));
    final answer = await propose(FakeAssistant(() => RulesAnswer(changes: [proposal(RuleAction.disable, key: socks)])));
    final change = answer.changes.single;
    expect(
      (change.action, change.after.id, change.after.builtInKey, change.after.enabled, change.after.memberId),
      (RuleAction.disable, null, "socks", false, me),
    );
  });

  test("drops changes to unknown rules and changes that change nothing", () async {
    final answer = await propose(
      FakeAssistant(
        () => RulesAnswer(
          changes: [
            proposal(RuleAction.change, key: "r999", name: "Kask"),
            proposal(RuleAction.change, name: "Kask"),
            proposal(RuleAction.change, key: keyOf("Gogle"), name: "Gogle"),
            proposal(RuleAction.enable, key: keyOf("Gogle")),
          ],
        ),
      ),
    );
    expect(answer.changes, isEmpty);
  });

  test("no answer is an error, shown by the sheet", () async {
    await expectLater(propose(FakeAssistant(() => throw Exception("offline"))), throwsException);
  });
}
