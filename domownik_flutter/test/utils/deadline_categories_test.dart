import "package:domownik/utils/deadline_categories.dart";
import "package:domownik/utils/deadline_labels.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

final _created = DateTime.utc(2026);

Deadline _deadline(DeadlineType type, {UuidValue? categoryId}) => Deadline(
  title: "x",
  type: type,
  categoryId: categoryId,
  dueOn: DateTime.utc(2027),
  repeat: DeadlineRepeat.once,
  createdAt: _created,
);

void main() {
  test("a deadline goes to its own category, its built-in one, or Inne", () {
    final own = UuidValue.fromString("01900000-0000-7000-8000-0000000000c1");
    final categories = resolveDeadlineCategories([
      DeadlineCategory(id: own, name: "Kocioł", icon: "wrench", createdAt: _created),
      DeadlineCategory(kind: DeadlineType.lease, hiddenAt: _created, createdAt: _created),
    ], const []);
    expect(deadlineCategoryOf(_deadline(DeadlineType.other, categoryId: own), categories)?.name, "Kocioł");
    expect(deadlineCategoryOf(_deadline(DeadlineType.passport), categories)?.kind, DeadlineType.idCard);
    expect(deadlineCategoryOf(_deadline(DeadlineType.lease), categories)?.kind, DeadlineType.other);
    // A deleted own category: back to the built-in type.
    final gone = UuidValue.fromString("01900000-0000-7000-8000-0000000000c2");
    expect(
      deadlineCategoryOf(_deadline(DeadlineType.invoice, categoryId: gone), categories)?.kind,
      DeadlineType.invoice,
    );
  });

  test("the newest change of a built-in category wins; legacy reminder days still count", () {
    final categories = resolveDeadlineCategories(
      [
        DeadlineCategory(kind: DeadlineType.carInsurance, name: "Stara", createdAt: _created),
        DeadlineCategory(kind: DeadlineType.carInsurance, name: "Nowa", createdAt: DateTime.utc(2026, 2)),
      ],
      [DeadlineReminder(type: DeadlineType.carInspection, daysBefore: "14,1")],
    );
    expect(categories.firstWhere((c) => c.kind == DeadlineType.carInsurance).name, "Nowa");
    expect(categories.firstWhere((c) => c.kind == DeadlineType.carInspection).daysBefore.toList(), [14, 1]);
  });
}
