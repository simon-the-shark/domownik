import "dart:convert";

import "package:domownik_client/domownik_client.dart";

import "../../../core/local_ai.dart";
import "../../../utils/ai_review.dart";
import "../models/rule_change.dart";
import "packing.dart";

/// The rules assistant's answer: the changes it proposes and a short note for the person.
typedef RulesProposal = ({List<RuleChange> changes, String? reply});

const _instruction =
    "You help a person edit the packing rules of a Polish household app. Each rule says what to pack and how many: "
    "amount once per trip (everyDays 0) or amount for every everyDays days of the trip, plus extra as a spare; it can "
    "apply only when the coldest temperature is below coldBelow °C, when the warmest reaches hotFrom °C, when rain or "
    "snow is expected, for trips tagged tag, never for trips tagged notTag, or for trips of at least minNights nights. Read the person's request and "
    "answer with the smallest set of changes that does what they asked: add a new rule, change a rule (give the whole "
    "rule after the change, with its id), disable or enable a rule (by id). Never touch rules the request is not "
    "about. Prefer changing an existing rule over adding a similar one. Write names in Polish, like the existing "
    "ones. Use \"\" for an empty text, 0 for no everyDays or minNights. In reply, say in one or two short sentences in "
    "Polish what you changed, or why you changed nothing.";

final _schema = objectSchema({
  "changes": {
    "type": "array",
    "items": objectSchema({
      "action": enumSchema(RuleAction.values.map((action) => action.name)),
      "id": stringSchema,
      "name": stringSchema,
      "category": enumSchema(PackingCategory.values.map((category) => category.name)),
      "amount": integerSchema,
      "everyDays": integerSchema,
      "extra": integerSchema,
      "coldBelow": stringSchema,
      "hotFrom": stringSchema,
      "rain": {"type": "boolean"},
      "snow": {"type": "boolean"},
      "tag": stringSchema,
      "notTag": stringSchema,
      "minNights": integerSchema,
    }),
  },
  "reply": stringSchema,
});

/// Asks the on-device assistant how to change [rules] (the person's, as listed on the rules screen) for [request];
/// [previous] is what it proposed before, when the person asks again to refine it. Null when it did not answer.
Future<RulesProposal?> proposeRuleChanges(
  LocalAi ai, {
  required String request,
  required List<EffectiveRule> rules,
  required List<String> tags,
  required UuidValue memberId,
  required DateTime now,
  List<RuleChange> previous = const [],
}) async {
  final ids = {for (final (index, rule) in rules.indexed) "r${index + 1}": rule};
  final listed = [for (final MapEntry(:key, :value) in ids.entries) jsonEncode(_ruleJson(value.rule, id: key))];
  final answer = await ai.ask(
    instruction: _instruction,
    prompt: [
      "Rules (one JSON object per line):",
      ...listed,
      if (tags.isNotEmpty) "Trip tags in use: ${tags.join(", ")}",
      if (previous.isNotEmpty) ...[
        "You proposed before (the person wants it different):",
        for (final change in previous) jsonEncode({"action": change.action.name, ..._ruleJson(change.after)}),
      ],
      "Request: $request",
    ].join("\n"),
    schema: _schema,
  );
  if (answer == null) return null;
  final changes = <RuleChange>[];
  for (final item in answer["changes"] is List<Object?> ? answer["changes"]! as List<Object?> : const <Object?>[]) {
    if (item is! Map<String, Object?>) continue;
    if (ruleChangeOf(item, ids, memberId: memberId, now: now) case final change?) changes.add(change);
  }
  return (changes: changes, reply: aiText(answer["reply"]));
}

/// One change from the assistant's [item], checked: null when it names no rule it knows, when it changes nothing, or
/// when the rule would be invalid (no name, a count below one).
RuleChange? ruleChangeOf(
  Map<String, Object?> item,
  Map<String, EffectiveRule> ids, {
  required UuidValue memberId,
  required DateTime now,
}) {
  final action = RuleAction.values.asNameMap()[item["action"]];
  final before = ids[item["id"]];
  switch (action) {
    case null:
      return null;
    case RuleAction.disable || RuleAction.enable:
      final enabled = action == RuleAction.enable;
      if (before == null || before.rule.enabled == enabled) return null;
      return RuleChange(
        action: action,
        before: before,
        after: ownRuleRow(before, memberId, now).copyWith(enabled: enabled),
      );
    case RuleAction.add || RuleAction.change:
      final name = aiText(item["name"]);
      final amount = item["amount"];
      if (name == null || amount is! num || amount < 1) return null;
      if (action == RuleAction.change && before == null) return null;
      final category = PackingCategory.values.asNameMap()[item["category"]] ?? before?.rule.category;
      final base = before == null
          ? PackingRule(
              name: name,
              category: category ?? PackingCategory.other,
              amount: 1,
              memberId: memberId,
              updatedAt: now,
            )
          : ownRuleRow(before, memberId, now);
      final after = base.copyWith(
        name: name,
        category: category ?? base.category,
        amount: amount.toInt(),
        everyDays: _positive(item["everyDays"]),
        extra: item["extra"] is num ? (item["extra"]! as num).toInt() : 0,
        coldBelow: _degrees(item["coldBelow"]),
        hotFrom: _degrees(item["hotFrom"]),
        rain: item["rain"] == true,
        snow: item["snow"] == true,
        tag: aiText(item["tag"]),
        notTag: aiText(item["notTag"]),
        minNights: _positive(item["minNights"]),
        enabled: true,
      );
      if (before != null && _same(before.rule, after)) return null;
      return RuleChange(action: before == null ? RuleAction.add : RuleAction.change, before: before, after: after);
  }
}

Map<String, Object?> _ruleJson(PackingRule rule, {String? id}) => {
  "id": ?id,
  "name": rule.name,
  "category": rule.category.name,
  "amount": rule.amount,
  if (rule.everyDays case final days? when days > 0) "everyDays": days,
  if (rule.extra != 0) "extra": rule.extra,
  "coldBelow": ?rule.coldBelow,
  "hotFrom": ?rule.hotFrom,
  if (rule.rain) "rain": true,
  if (rule.snow) "snow": true,
  "tag": ?rule.tag,
  "notTag": ?rule.notTag,
  "minNights": ?rule.minNights,
  if (!rule.enabled) "enabled": false,
};

bool _same(PackingRule a, PackingRule b) =>
    a.name == b.name &&
    a.category == b.category &&
    a.amount == b.amount &&
    a.everyDays == b.everyDays &&
    a.extra == b.extra &&
    a.coldBelow == b.coldBelow &&
    a.hotFrom == b.hotFrom &&
    a.rain == b.rain &&
    a.snow == b.snow &&
    a.tag == b.tag &&
    a.notTag == b.notTag &&
    a.minNights == b.minNights &&
    a.enabled == b.enabled;

int? _positive(Object? value) => value is num && value > 0 ? value.toInt() : null;

/// A temperature the assistant wrote as text ("-5", "25"); null when empty or not a sensible one.
int? _degrees(Object? value) {
  final degrees = switch (value) {
    final num n => n.toInt(),
    final String text => int.tryParse(text.trim().replaceAll("°", "").replaceAll("C", "").trim()),
    _ => null,
  };
  return degrees != null && degrees.abs() <= _maxDegrees ? degrees : null;
}

const _maxDegrees = 60;
