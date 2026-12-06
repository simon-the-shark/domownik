import "package:clock/clock.dart";
import "package:domownik/features/deadlines/utils/deadline_rules.dart";
import "package:domownik/features/deadlines/utils/seasonal_templates.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

Deadline _due(DateTime dueOn) => Deadline(
  title: "x",
  type: DeadlineType.other,
  dueOn: dueOn,
  repeat: DeadlineRepeat.once,
  createdAt: DateTime.utc(2026),
);

void main() {
  test("next occurrence", () {
    expect(nextDeadline(DateTime.utc(2026, 12, 10), DeadlineRepeat.once), isNull);
    expect(nextDeadline(DateTime.utc(2026, 12, 10), DeadlineRepeat.yearly), DateTime.utc(2027, 12, 10));
    expect(nextDeadline(DateTime.utc(2028, 2, 29), DeadlineRepeat.yearly), DateTime.utc(2029, 2, 28));
    expect(nextDeadline(DateTime.utc(2026, 12, 10), DeadlineRepeat.everyTwoYears), DateTime.utc(2028, 12, 10));
  });

  test("groups by how soon", () {
    withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () {
      expect(deadlineGroup(_due(DateTime.utc(2026, 12))), DeadlineGroup.week);
      expect(deadlineGroup(_due(DateTime.utc(2026, 12, 12))), DeadlineGroup.week);
      expect(deadlineGroup(_due(DateTime.utc(2027, 1, 14))), DeadlineGroup.soon);
      expect(deadlineGroup(_due(DateTime.utc(2027, 4, 30))), DeadlineGroup.later);
    });
  });

  test("seasonal templates land on their next date", () {
    withClock(Clock.fixed(DateTime(2026, 12, 5, 9)), () {
      final templates = seasonalTemplates();
      expect(templates.map((template) => template.dueOn), [
        DateTime.utc(2027, 4),
        DateTime.utc(2027, 11),
        DateTime.utc(2027, 4, 30),
        DateTime.utc(2027, 10),
        DateTime.utc(2027, 3),
      ]);
      expect(templates[2].title, "PIT za 2026");
    });
  });
}
