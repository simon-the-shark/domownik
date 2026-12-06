import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

/// Person A's share for a "shared" expense in [category]: its exception, or the household ratio.
int ratioFor(ExpenseCategory category, IMap<ExpenseCategory, int> exceptions, int householdRatioA) =>
    exceptions[category] ?? householdRatioA;
