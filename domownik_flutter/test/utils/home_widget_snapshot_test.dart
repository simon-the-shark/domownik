import "dart:convert";

import "package:clock/clock.dart";
import "package:domownik/utils/home_widget_snapshot.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  const links = (
    shopping: "domownik://app/shopping",
    addToShopping: "domownik://app/shopping?focus=true",
    calendar: "domownik://app/calendar",
    medicine: "domownik://app/medicine",
    settlement: "domownik://app/expenses/settlement",
    deadlines: "domownik://app/deadlines",
    newExpense: "domownik://app/expenses/new",
  );

  test("the widgets get worded rows and links", () {
    withClock(Clock.fixed(DateTime(2026, 12, 6, 12)), () {
      final created = DateTime.utc(2026, 12);
      final HomeWidgetInputs inputs = (
        shopping: [
          for (var i = 0; i < 10; i++)
            ShoppingItem(
              id: UuidValue.fromString("0190a3f2-0000-7000-8000-00000000000$i"),
              name: "Produkt $i",
              quantity: i == 0 ? 2 : null,
              unit: i == 0 ? "l" : null,
              section: ShopSection.other,
              source: ShoppingSource.manual,
              createdAt: created,
            ),
        ],
        tasks: [
          Task(title: "Śmieci", dueOn: DateTime.utc(2026, 12, 6), repeat: TaskRepeat.none, createdAt: created),
          Task(title: "Pranie", dueOn: DateTime.utc(2026, 12, 4), repeat: TaskRepeat.none, createdAt: created),
          Task(title: "Kiedyś", repeat: TaskRepeat.none, createdAt: created),
          Task(title: "Jutro", dueOn: DateTime.utc(2026, 12, 7), repeat: TaskRepeat.none, createdAt: created),
        ],
        medicines: [
          Medicine(
            name: "Sensor",
            kind: MedicineKind.diabetes,
            nextPurchaseOn: DateTime.utc(2026, 12, 11),
            createdAt: created,
          ),
        ],
        deadlines: [
          Deadline(
            title: "OC",
            type: DeadlineType.carInsurance,
            dueOn: DateTime.utc(2026, 12, 13),
            repeat: DeadlineRepeat.yearly,
            createdAt: created,
          ),
        ],
        monthExpenses: const [],
        household: null,
        undatedTasks: false,
      );
      final snapshot = jsonDecode(homeWidgetSnapshot(inputs, links)) as Map<String, Object?>;
      final shopping = snapshot["shopping"]! as Map<String, Object?>;
      expect(shopping["count"], 10);
      expect((shopping["rows"]! as List).length, 8);
      expect((shopping["rows"]! as List).first, {
        "id": "0190a3f2-0000-7000-8000-000000000000",
        "label": "Produkt 0",
        "detail": "2 l",
      });
      expect(shopping["more"], isNotEmpty);
      expect((shopping["add"]! as Map)["open"], links.addToShopping);
      final today = snapshot["today"]! as Map<String, Object?>;
      final rows = [for (final row in today["rows"]! as List) row as Map<String, Object?>];
      // Overdue task first, then today's, then the supply and the deadline of the coming week.
      expect([for (final row in rows) row["label"]], ["Pranie", "Śmieci", "Sensor", "OC"]);
      expect([for (final row in rows) row["kind"]], ["task", "task", "supply", "deadline"]);
      expect(rows.first["urgent"], isTrue);
      expect(today["next"], "");
      final deadlines = snapshot["deadlines"]! as Map<String, Object?>;
      expect(deadlines["nearest"], containsPair("value", "7"));
      expect(deadlines["nearest"], containsPair("label", "OC"));
      expect(deadlines["rows"], isEmpty);
      expect(deadlines["more"], "");
      final tasks = snapshot["tasks"]! as Map<String, Object?>;
      // Overdue first, then by day; the one without a day only with the setting on.
      expect([for (final row in tasks["rows"]! as List) (row as Map)["label"]], ["Pranie", "Śmieci", "Jutro"]);
      expect(tasks["count"], 3);
      expect(((tasks["rows"]! as List).first as Map)["urgent"], isTrue);
      final all = jsonDecode(
        homeWidgetSnapshot((
          shopping: inputs.shopping,
          tasks: inputs.tasks,
          medicines: inputs.medicines,
          deadlines: inputs.deadlines,
          monthExpenses: inputs.monthExpenses,
          household: null,
          undatedTasks: true,
        ), links),
      ) as Map<String, Object?>;
      final allTasks = all["tasks"]! as Map<String, Object?>;
      expect([for (final row in allTasks["rows"]! as List) (row as Map)["detail"]].last, "bez terminu");
      expect(allTasks["count"], 4);
      expect((snapshot["expense"]! as Map)["open"], links.newExpense);
      expect((snapshot["balance"]! as Map)["label"], "");
      expect((snapshot["balance"]! as Map)["settled"], isFalse);
    });
  });

  test("an empty day names what comes next, and the countdown handles today and overdue", () {
    withClock(Clock.fixed(DateTime(2026, 12, 6, 12)), () {
      final created = DateTime.utc(2026, 12);
      Deadline deadline(String title, DateTime dueOn) => Deadline(
        title: title,
        type: DeadlineType.other,
        dueOn: dueOn,
        repeat: DeadlineRepeat.once,
        createdAt: created,
      );
      HomeWidgetInputs inputs(List<Deadline> deadlines) => (
        shopping: const [],
        tasks: const [],
        medicines: const [],
        deadlines: deadlines,
        monthExpenses: const [],
        household: null,
        undatedTasks: false,
      );
      Map<String, Object?> snapshot(List<Deadline> deadlines) =>
          jsonDecode(homeWidgetSnapshot(inputs(deadlines), links)) as Map<String, Object?>;

      final far = snapshot([deadline("PIT", DateTime.utc(2027, 4, 30)), deadline("Ekuz", DateTime.utc(2027, 1, 29))]);
      final today = far["today"]! as Map<String, Object?>;
      expect(today["rows"], isEmpty);
      expect(today["next"], allOf(contains("Ekuz"), contains("54")));
      final deadlines = far["deadlines"]! as Map<String, Object?>;
      expect(deadlines["nearest"], containsPair("value", "54"));
      expect(deadlines["nearest"], containsPair("label", "Ekuz"));
      expect([for (final row in deadlines["rows"]! as List) (row as Map)["label"]], ["PIT"]);
      expect(deadlines["more"], isNotEmpty);
      expect((far["shopping"]! as Map)["count"], 0);

      final due = snapshot([deadline("OC", DateTime.utc(2026, 12, 6))])["deadlines"]! as Map<String, Object?>;
      expect(due["nearest"], containsPair("unit", ""));
      final late = snapshot([deadline("OC", DateTime.utc(2026, 12, 3))])["deadlines"]! as Map<String, Object?>;
      expect(late["nearest"], allOf(containsPair("value", "3"), containsPair("urgent", true)));

      final none = snapshot(const []);
      expect((none["deadlines"]! as Map)["nearest"], isNull);
      expect((none["today"]! as Map)["next"], "");
    });
  });
}
