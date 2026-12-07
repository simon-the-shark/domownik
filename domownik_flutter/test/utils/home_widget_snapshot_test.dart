import "dart:convert";

import "package:clock/clock.dart";
import "package:domownik/utils/home_widget_snapshot.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  const links = (
    shopping: "domownik://app/shopping",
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
      final tasks = (snapshot["tasks"]! as Map<String, Object?>)["rows"]! as List;
      expect([for (final row in tasks) (row as Map)["label"]], ["Śmieci", "Pranie"]);
      final supplies = (snapshot["supplies"]! as Map<String, Object?>)["rows"]! as List;
      expect((supplies.single as Map)["label"], "Sensor");
      expect((snapshot["expense"]! as Map)["open"], links.newExpense);
      expect((snapshot["balance"]! as Map)["label"], "");
    });
  });
}
