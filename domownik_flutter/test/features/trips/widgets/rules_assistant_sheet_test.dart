import "package:domownik/features/trips/widgets/rules_assistant_sheet.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";

import "../../../testing/fake_assistant.dart";
import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("a correction is sent together with the request it corrects", (tester) async {
    usePhoneSize(tester);
    final assistant = FakeAssistant(
      () => RulesAnswer(
        changes: [
          RuleProposal(
            action: RuleAction.add,
            rule: ListedRule(name: "Kask", category: PackingCategory.gear, amount: 1),
          ),
        ],
      ),
    );
    await pumpApp(
      tester,
      RulesAssistantSheet(
        assistant: assistant,
        rules: const [],
        tags: const [],
        memberId: fixtureHouseholdState().me!.id!,
      ),
      overrides: widgetTestOverrides(),
    );

    await tester.enterText(find.byType(EditableText), "Na narty kask");
    await tester.pump();
    await tester.tap(find.text(t.trips.assistant.propose));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), "a jednak dwa");
    await tester.pump();
    await tester.tap(find.text(t.trips.assistant.again));
    await tester.pumpAndSettle();

    expect(assistant.requests, ["Na narty kask", "a jednak dwa"]);
    expect(assistant.earlier, [
      isEmpty,
      ["Na narty kask"],
    ]);
  });
}
