import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";

import "../../../models/deadline_category_info.dart";
import "../../../utils/blank_to_null.dart";
import "../../../utils/dates.dart";
import "../../../utils/deadline_labels.dart";
import "../models/deadline_form.dart";

/// The category of the [deadline] being edited, the one the message's [proposed] type goes to, or the first one.
DeadlineCategoryInfo? initialCategory(
  Deadline? deadline,
  DeadlineType? proposed,
  IList<DeadlineCategoryInfo> categories,
) {
  final visible = categories.where((category) => !category.hidden);
  return switch ((deadline, proposed)) {
        (final Deadline existing, _) => deadlineCategoryOf(existing, categories),
        (null, final DeadlineType type) =>
          visible.where((category) => category.kind == canonicalDeadlineKind(type)).firstOrNull,
        _ => null,
      } ??
      visible.firstOrNull;
}

/// The row to save from the form: [before] with its changes, or a new deadline. Without a [category] (they have not
/// loaded) the deadline keeps its own.
Deadline deadlineRow(
  Deadline? before, {
  required DeadlineForm form,
  required DeadlineCategoryInfo? category,
  required DateTime due,
  required UuidValue? memberId,
  required DeadlineRepeat repeat,
}) {
  final dueOn = storeDay(due);
  final base =
      before ??
      Deadline(title: "", type: DeadlineType.other, dueOn: dueOn, repeat: repeat, createdAt: clock.now().toUtc());
  return base.copyWith(
    title: form.title.trim(),
    type: category?.type ?? base.type,
    dueOn: dueOn,
    memberId: memberId,
    repeat: repeat,
    notes: form.notes.blankToNull,
    categoryId: category == null ? base.categoryId : category.id,
  );
}
