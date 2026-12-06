import "package:domownik/features/expenses/api/split_schemes_provider.dart";
import "package:domownik/features/expenses/expenses.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/category_ratios_provider.dart";
import "package:domownik/utils/expense_labels.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("lists category exceptions and saved schemes", (tester) async {
    usePhoneSize(tester);
    await pumpApp(
      tester,
      SplitRulesScreen(onBack: () {}),
      overrides: [
        ...widgetTestOverrides(),
        categoryRatiosProvider.overrideWith((ref) => Stream.value({ExpenseCategory.bills: 5000}.lock)),
        splitSchemesProvider.overrideWith(
          (ref) => Stream.value(
            [
              SplitScheme(
                name: "Kosmetyki osobno",
                store: "Rossmann",
                split: SplitKind.onlyB,
                category: ExpenseCategory.cosmetics,
                createdAt: DateTime.utc(2026),
              ),
            ].lock,
          ),
        ),
      ],
    );
    await tester.pump();

    spotText(t.expenses.ratios.householdTitle).existsOnce();
    spotText(t.expenses.ratios.exception).existsOnce();
    spotText(expenseCategoryName(ExpenseCategory.bills)).existsOnce();
    spotText("50/50").existsAtLeastOnce();
    await act.tap(spotText(expenseCategoryName(ExpenseCategory.bills)));
    await tester.pumpAndSettle();
    spotText(t.expenses.ratios.ownRatio).existsOnce();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text("Kosmetyki osobno"), 200);
    spotTextWhere((text) => text.startsWith("Rossmann · ")).existsOnce();
  });
}
