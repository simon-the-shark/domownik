import "package:domownik_client/domownik_client.dart";

import "../../../core/assistant.dart";
import "../models/rule_change.dart";
import "packing.dart";

/// The rules assistant's answer: the changes it proposes and a short note for the person.
typedef RulesProposal = ({List<RuleChange> changes, String? reply});

/// Asks the assistant on the server how to change [rules] (the person's, as listed on the rules screen) for
/// [request]; [previous] is what it proposed for the [earlier] requests, when the person asks again to refine it. Throws when there is no
/// answer.
Future<RulesProposal> proposeRuleChanges(
  Assistant assistant, {
  required String request,
  required List<EffectiveRule> rules,
  required List<String> tags,
  required UuidValue memberId,
  required DateTime now,
  List<RuleChange> previous = const [],
  List<String> earlier = const [],
}) async {
  final keys = {for (final (index, rule) in rules.indexed) "r${index + 1}": rule};
  final answer = await assistant.packingRules(
    request: request,
    rules: [for (final MapEntry(:key, :value) in keys.entries) _listed(value.rule, key: key)],
    tags: tags,
    previous: [
      for (final change in previous)
        RuleProposal(
          action: change.action,
          rule: _listed(
            change.after,
            key: keys.entries.where((entry) => entry.value == change.before).map((entry) => entry.key).firstOrNull,
          ),
        ),
    ],
    earlier: earlier,
  );
  return (
    changes: [for (final proposal in answer.changes) ?ruleChangeOf(proposal, keys, memberId: memberId, now: now)],
    reply: answer.reply,
  );
}

/// One change from the assistant's [proposal], checked: null when it names no rule it was given, or when it changes
/// nothing. The server already dropped rules without a name or a count.
RuleChange? ruleChangeOf(
  RuleProposal proposal,
  Map<String, EffectiveRule> rules, {
  required UuidValue memberId,
  required DateTime now,
}) {
  final RuleProposal(:action, :rule) = proposal;
  final before = action == RuleAction.add ? null : rules[rule.key];
  if (action != RuleAction.add && before == null) return null;
  final PackingRule after;
  switch (action) {
    case RuleAction.disable || RuleAction.enable:
      after = ownRuleRow(before!, memberId, now).copyWith(enabled: action == RuleAction.enable);
    case RuleAction.add || RuleAction.change:
      final base = before == null
          ? PackingRule(name: rule.name, category: PackingCategory.other, amount: 1, memberId: memberId, updatedAt: now)
          : ownRuleRow(before, memberId, now);
      after = base.copyWith(
        name: rule.name,
        category: rule.category ?? base.category,
        amount: rule.amount,
        everyDays: rule.everyDays,
        extra: rule.extra,
        coldBelow: rule.coldBelow,
        hotFrom: rule.hotFrom,
        rain: rule.rain,
        snow: rule.snow,
        tag: rule.tag,
        notTag: rule.notTag,
        minNights: rule.minNights,
        enabled: true,
      );
  }
  if (before != null && _same(before.rule, after)) return null;
  return RuleChange(action: action, before: before, after: after);
}

ListedRule _listed(PackingRule rule, {required String? key}) => ListedRule(
  key: key,
  name: rule.name,
  category: rule.category,
  amount: rule.amount,
  everyDays: rule.everyDays,
  extra: rule.extra,
  coldBelow: rule.coldBelow,
  hotFrom: rule.hotFrom,
  rain: rule.rain,
  snow: rule.snow,
  tag: rule.tag,
  notTag: rule.notTag,
  minNights: rule.minNights,
  enabled: rule.enabled,
);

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
