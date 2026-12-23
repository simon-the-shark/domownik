import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_save.dart";
import "../../../models/deadline_category_info.dart";
import "../../../models/pending_attachment.dart";
import "../../../providers/attachments_provider.dart";
import "../../../providers/deadline_categories_provider.dart";
import "../../../providers/inbox_provider.dart";
import "../../../utils/dates.dart";
import "../../../utils/deadline_labels.dart";
import "../../../utils/validate_form.dart";
import "../api/deadlines_repository.dart";
import "../models/deadline_form.dart";
import "../utils/deadline_row.dart";
import "../utils/deadline_rules.dart";

/// The deadline form as it stands: the typed texts, what is picked, and saving both.
class DeadlineEditing {
  const DeadlineEditing._({
    required this.form,
    required this.categories,
    required this.category,
    required this.picked,
    required this.pickCategory,
    required this.due,
    required this.whose,
    required this.repeat,
    required this.pickRepeat,
    required this.pending,
    required this.save,
  });

  final DeadlineFormForm form;

  /// The categories to pick from.
  final List<DeadlineCategoryInfo> categories;
  final DeadlineCategoryInfo? category;

  /// The [category] when the person picked it, null while it is only proposed.
  final DeadlineCategoryInfo? picked;

  /// Picks a category; it names a deadline that has no name of its own yet.
  final ValueChanged<DeadlineCategoryInfo> pickCategory;

  /// A local date.
  final ValueNotifier<DateTime> due;
  final ValueNotifier<UuidValue?> whose;

  /// As picked, before that what is usual for the category.
  final DeadlineRepeat repeat;
  final ValueChanged<DeadlineRepeat> pickRepeat;

  /// Files that wait for the deadline to be saved.
  final ValueNotifier<List<PendingAttachment>> pending;
  final VoidCallback save;
}

/// The state of the deadline form: a new deadline, also one from the e-mail message [inbox] or with a [photo], or
/// [deadline]. [onSaved] runs once it is stored.
DeadlineEditing useDeadlineForm(
  WidgetRef ref, {
  required Deadline? deadline,
  required InboxDocument? inbox,
  required PendingAttachment? photo,
  required VoidCallback onSaved,
}) {
  final proposed = inbox?.deadlineType;
  final form = DeadlineFormForm(
    useFormGroup(() => DeadlineFormForm.formElements(_textsOf(deadline, inbox))),
    null,
    null,
  );
  final categories = ref.watch(deadlineCategoriesProvider).value ?? const IListConst<DeadlineCategoryInfo>([]);
  final visible = categories.where((category) => !category.hidden).toList();
  final picked = useState<DeadlineCategoryInfo?>(null);
  final category =
      visible.where((category) => picked.value?.isSameAs(category) ?? false).firstOrNull ??
      initialCategory(deadline, proposed, categories);
  final due = useState(switch (deadline?.dueOn ?? inbox?.dueOn) {
    final day? => readDay(day),
    null => today(),
  });
  final whose = useState(deadline?.memberId);
  final pickedRepeat = useState(deadline?.repeat);
  final repeat = pickedRepeat.value ?? usualRepeat(category?.kind ?? proposed);
  final pending = useState<List<PendingAttachment>>([?photo]);

  void pickCategory(DeadlineCategoryInfo value) {
    final title = form.titleControl.value?.trim() ?? "";
    // The name filled in so far: the category's, or the message's type before the categories loaded.
    final previous = {?category?.name, if (deadline == null && proposed != null) deadlineTypeName(proposed)};
    if (title.isEmpty || previous.contains(title)) form.titleControl.value = value.name;
    picked.value = value;
  }

  final save = useSave(() async {
    if (!validateForm(form.form)) return;
    final row = deadlineRow(
      deadline,
      form: form.model,
      category: category,
      due: due.value,
      memberId: whose.value,
      repeat: repeat,
    );
    final saved = await ref.read(deadlinesRepositoryProvider.notifier).save(row, before: deadline);
    if (saved.id case final id?) {
      await ref
          .read(attachmentWriterProvider.notifier)
          .addPending(kind: AttachmentOwner.deadline, ownerId: id, pending: pending.value);
      if (inbox != null) {
        await ref.read(inboxActionsProvider.notifier).markSaved(inbox, kind: AttachmentOwner.deadline, savedId: id);
      }
    }
    onSaved();
  });

  return DeadlineEditing._(
    form: form,
    categories: visible,
    category: category,
    picked: picked.value,
    pickCategory: pickCategory,
    due: due,
    whose: whose,
    repeat: repeat,
    pickRepeat: (value) => pickedRepeat.value = value,
    pending: pending,
    save: save,
  );
}

DeadlineForm _textsOf(Deadline? deadline, InboxDocument? inbox) => switch ((deadline, inbox)) {
  (final deadline?, _) => DeadlineForm(title: deadline.title, notes: deadline.notes ?? ""),
  (null, final inbox?) => DeadlineForm(
    title: inbox.title ?? (inbox.deadlineType == null ? "" : deadlineTypeName(inbox.deadlineType!)),
    notes: inbox.subject,
  ),
  _ => const DeadlineForm(),
};
