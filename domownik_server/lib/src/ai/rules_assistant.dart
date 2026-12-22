import "dart:convert";

import "../generated/protocol.dart";
import "ai_model.dart";
import "ai_values.dart";

const _instruction =
    "You help a person edit the packing rules of a Polish household app. Each rule says what to pack and how many: "
    "amount once per trip (everyDays null) or amount for every everyDays days of the trip, plus extra as a spare; it "
    "can apply only when the coldest temperature is below coldBelow °C, when the warmest reaches hotFrom °C, when rain "
    "or snow is expected, for trips tagged tag, never for trips tagged notTag, or for trips of at least minNights "
    "nights. Read the person's request and answer with the smallest set of changes that does what they asked: add a "
    "new rule, change a rule (give the whole rule after the change, with its key), disable or enable a rule (by key). "
    "Never touch rules the request is not about. Prefer changing an existing rule over adding a similar one, and "
    "enabling a disabled one over adding it again. In a changed rule copy every value that stays, conditions included. "
    "When the person no longer wants something packed, disable its rule. Use a condition only when they mention one; "
    "for a kind of trip use a tag in use when one fits. When you already proposed changes, answer with the complete new "
    "set: the earlier changes that still hold together with the corrected ones. Write names in Polish, like the "
    "existing ones.";

final _schema = objectSchema({
  "changes": {
    "type": "ARRAY",
    "items": objectSchema({
      "action": enumSchema(RuleAction.values, "What to do", nullable: false),
      "key": textSchema("The changed rule's key, e.g. r12; null for a new rule"),
      "name": textSchema("What to pack"),
      "category": enumSchema(PackingCategory.values, "Section of the packing list"),
      "amount": integerSchema("How many, at least 1"),
      "everyDays": integerSchema("Amount is for this many days; null for once per trip"),
      "extra": integerSchema("Spares added on top"),
      "coldBelow": integerSchema("Only when colder than this, °C"),
      "hotFrom": integerSchema("Only when at least this warm, °C"),
      "rain": {"type": "BOOLEAN", "description": "Only when rain is expected"},
      "snow": {"type": "BOOLEAN", "description": "Only when snow is expected"},
      "tag": textSchema("Only for trips with this tag"),
      "notTag": textSchema("Never for trips with this tag"),
      "minNights": integerSchema("Only for trips of at least this many nights"),
    }),
  },
  "reply": textSchema("One or two short sentences in Polish: what you changed, or why nothing"),
});

const _maxChanges = 50;
const _maxAmount = 1000;
const _maxDays = 365;
const _maxDegrees = 60;

/// Asks how to change [rules] for [request]; [previous] is what the assistant proposed before, when the person asks
/// again after the [earlier] requests. Null when the model gave no answer. The app checks the changes against its rules and shows them to the
/// person, who picks what to save.
Future<RulesAnswer?> proposeRules(
  AiModel ai, {
  required String request,
  required List<ListedRule> rules,
  required List<String> tags,
  required List<RuleProposal> previous,
  List<String> earlier = const [],
}) async {
  final answer = await ai.ask(
    instruction: _instruction,
    prompt: [
      "Rules (one JSON object per line):",
      for (final rule in rules) jsonEncode(_ruleJson(rule)),
      if (tags.isNotEmpty) "Trip tags in use: ${tags.join(", ")}",
      if (earlier.isNotEmpty) ...["The person asked before:", for (final text in earlier) "- $text"],
      if (previous.isNotEmpty) ...[
        "You proposed before (the person wants it different):",
        for (final change in previous) jsonEncode({"action": change.action.name, ..._ruleJson(change.rule)}),
      ],
      "Request: $request",
    ].join("\n"),
    schema: _schema,
  );
  if (answer == null) return null;
  final changes = answer["changes"];
  return RulesAnswer(
    changes: [
      if (changes is List)
        for (final item in changes.take(_maxChanges))
          if (item is Map<String, Object?>) ?_proposal(item),
    ],
    reply: aiText(answer["reply"], maxLength: 1000),
  );
}

RuleProposal? _proposal(Map<String, Object?> item) {
  final action = aiEnum(RuleAction.values, item["action"]);
  if (action == null) return null;
  final name = aiText(item["name"], maxLength: 100);
  final amount = aiCount(item["amount"], max: _maxAmount);
  // Turning a rule on or off needs only its key.
  final whole = action == RuleAction.add || action == RuleAction.change;
  if (whole && (name == null || amount == null)) return null;
  return RuleProposal(
    action: action,
    rule: ListedRule(
      key: aiText(item["key"], maxLength: 10),
      name: name ?? "",
      category: aiEnum(PackingCategory.values, item["category"]),
      amount: amount ?? 1,
      everyDays: aiCount(item["everyDays"], max: _maxDays),
      extra: aiCount(item["extra"], max: _maxAmount) ?? 0,
      coldBelow: _degrees(item["coldBelow"]),
      hotFrom: _degrees(item["hotFrom"]),
      rain: item["rain"] == true,
      snow: item["snow"] == true,
      tag: aiText(item["tag"], maxLength: 50),
      notTag: aiText(item["notTag"], maxLength: 50),
      minNights: aiCount(item["minNights"], max: _maxDays),
    ),
  );
}

Map<String, Object?> _ruleJson(ListedRule rule) => {
  "key": ?rule.key,
  "name": rule.name,
  "category": ?rule.category?.name,
  "amount": rule.amount,
  "everyDays": ?rule.everyDays,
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

int? _degrees(Object? value) {
  final degrees = switch (value) {
    final num number when number.isFinite => number.toInt(),
    final String text => int.tryParse(text.trim()),
    _ => null,
  };
  return degrees != null && degrees.abs() <= _maxDegrees ? degrees : null;
}
