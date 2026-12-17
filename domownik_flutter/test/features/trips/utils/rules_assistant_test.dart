import "package:clock/clock.dart";
import "package:domownik/features/trips/api/packing_provider.dart";
import "package:domownik/features/trips/models/rule_change.dart";
import "package:domownik/features/trips/utils/packing.dart";
import "package:domownik/features/trips/utils/rules_assistant.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_local_ai.dart";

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
  String idOf(String name) => "r${rules.indexWhere((rule) => rule.rule.name == name) + 1}";

  Map<String, Object?> rule(String action, {String id = "", required String name, Object? amount = 1}) => {
    "action": action,
    "id": id,
    "name": name,
    "category": "gear",
    "amount": amount,
    "everyDays": 0,
    "extra": 0,
    "coldBelow": "",
    "hotFrom": "",
    "rain": false,
    "snow": false,
    "tag": "narty",
    "minNights": 0,
  };

  Future<RulesProposal?> propose(Map<String, Object?>? answer) => proposeRuleChanges(
    FakeLocalAi(ready: true, answer: (_) => answer),
    request: "Na narty kask i dwie pary gogli",
    rules: rules,
    tags: ["narty"],
    memberId: me,
    now: now,
  );

  test("sends the rules and the request, and maps adding and changing", () async {
    final ai = FakeLocalAi(
      ready: true,
      answer: (_) => {
        "changes": [rule("add", name: "Kask"), rule("change", id: idOf("Gogle"), name: "Gogle", amount: 2)],
        "reply": "Dodałem kask i drugie gogle.",
      },
    );
    final proposal = await proposeRuleChanges(
      ai,
      request: "Na narty kask i dwie pary gogli",
      rules: rules,
      tags: ["narty"],
      memberId: me,
      now: now,
    );
    expect(ai.prompts.single, allOf(contains('"name":"Gogle"'), contains("Request: Na narty kask")));
    expect(ai.photos.single, isNull);
    final [add, change] = proposal!.changes;
    expect(
      (add.action, add.before, add.after.name, add.after.tag, add.after.memberId),
      (RuleAction.add, null, "Kask", "narty", me),
    );
    expect((change.action, change.after.id, change.after.amount), (RuleAction.change, skis.id, 2));
    expect(proposal.reply, "Dodałem kask i drugie gogle.");
  });

  test("a built-in rule is switched off with this person's own row", () async {
    final socks = idOf(builtInName("socks"));
    final proposal = await propose({
      "changes": [
        {...rule("disable", id: socks, name: ""), "action": "disable"},
      ],
      "reply": "",
    });
    final change = proposal!.changes.single;
    expect(
      (change.action, change.after.id, change.after.builtInKey, change.after.enabled, change.after.memberId),
      (RuleAction.disable, null, "socks", false, me),
    );
  });

  test("drops changes to unknown rules, invalid rules and changes that change nothing", () async {
    final proposal = await propose({
      "changes": [
        rule("change", id: "r999", name: "Kask"),
        rule("add", name: ""),
        rule("add", name: "Kask", amount: 0),
        rule("change", id: idOf("Gogle"), name: "Gogle"),
        rule("enable", id: idOf("Gogle"), name: "Gogle"),
        "not a rule",
      ],
      "reply": "",
    });
    expect(proposal!.changes, isEmpty);
  });

  test("no answer means no proposal", () async {
    expect(await withClock(Clock.fixed(now), () => propose(null)), isNull);
  });
}
