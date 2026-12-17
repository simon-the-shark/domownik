import "package:domownik_client/domownik_client.dart";

import "../utils/packing.dart";

/// What the rules assistant proposes to do with one packing rule.
enum RuleAction { add, change, disable, enable }

/// One proposed change: the rule as it is now ([before], null for a new one) and the row to save ([after]).
class RuleChange {
  const RuleChange({required this.action, required this.before, required this.after});

  final RuleAction action;
  final EffectiveRule? before;
  final PackingRule after;
}
