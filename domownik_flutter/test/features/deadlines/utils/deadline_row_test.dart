import "package:domownik/features/deadlines/models/deadline_form.dart";
import "package:domownik/features/deadlines/utils/deadline_row.dart";
import "package:domownik/models/deadline_category_info.dart";
import "package:domownik/utils/deadline_categories.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  final categories = resolveDeadlineCategories(const IListConst([]), const IListConst([]));
  final own = UuidValue.fromString("01900000-0000-7000-8000-0000000000c1");
  final existing = Deadline(
    title: "Kominiarz",
    type: DeadlineType.other,
    dueOn: DateTime.utc(2027, 3),
    repeat: DeadlineRepeat.yearly,
    categoryId: own,
    notes: "Rano",
    createdAt: DateTime.utc(2026),
  );

  Deadline row(Deadline? before, DeadlineCategoryInfo? category) => deadlineRow(
    before,
    form: const DeadlineForm(title: " Przegląd ", notes: " "),
    category: category,
    due: DateTime(2027, 5, 4),
    memberId: null,
    repeat: DeadlineRepeat.once,
  );

  test("the proposed category follows the message's type", () {
    expect(initialCategory(null, null, categories), categories.first);
    expect(initialCategory(null, DeadlineType.carInspection, categories)?.kind, DeadlineType.carInspection);
  });

  test("a picked category replaces the deadline's own, none (not loaded yet) leaves it", () {
    final inspection = categories.firstWhere((category) => category.kind == DeadlineType.carInspection);
    final picked = row(existing, inspection);
    expect((picked.type, picked.categoryId), (DeadlineType.carInspection, null));
    expect((picked.title, picked.notes, picked.dueOn), ("Przegląd", null, DateTime.utc(2027, 5, 4)));

    expect(row(existing, null).categoryId, own);
    expect(row(null, null).type, DeadlineType.other);
  });
}
