import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_ai_review.dart";
import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_single_run.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/deadline_category_info.dart";
import "../../../models/household_state.dart";
import "../../../models/pending_attachment.dart";
import "../../../models/scanned_photo.dart";
import "../../../providers/attachments_provider.dart";
import "../../../providers/deadline_categories_provider.dart";
import "../../../providers/inbox_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/ai_review.dart";
import "../../../utils/dates.dart";
import "../../../utils/deadline_labels.dart";
import "../../../utils/review_field.dart";
import "../../../widgets/ai_review_card.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_date_picker.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../../../widgets/record_attachments.dart";
import "../api/deadlines_repository.dart";
import "../models/deadline_form.dart";
import "../utils/deadline_repeat_name.dart";
import "../utils/document_review.dart";
import "../utils/document_text.dart";
import "deadline_categories_sheet.dart";

/// Add or edit a deadline. Picking a category fills in the name while it is still empty or the previous category's
/// name.
class DeadlineSheet extends HookConsumerWidget {
  const DeadlineSheet({
    required this.deadline,
    required this.household,
    required this.onDeleted,
    this.scan,
    this.photo,
    this.inbox,
    super.key,
  });

  final Deadline? deadline;

  /// What a document photo told about a new deadline (the camera button).
  final DocumentScan? scan;

  /// The document photo [scan] was read from (the camera button): attached to the new deadline on save, and checked
  /// by the on-device assistant.
  final ScannedPhoto? photo;

  /// The household e-mail message a new deadline is made from; its files move to the deadline on save.
  final InboxDocument? inbox;
  final HouseholdState? household;
  final void Function(Deadline deadline, List<Attachment> files) onDeleted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.deadlines.sheet;
    final deadline = this.deadline;
    final form = DeadlineFormForm(
      useFormGroup(
        () => DeadlineFormForm.formElements(
          DeadlineForm(
            title:
                deadline?.title ??
                inbox?.title ??
                switch (scan?.type) {
                  final scanned? => deadlineTypeName(scanned),
                  null => "",
                },
            notes: deadline?.notes ?? inbox?.subject ?? "",
          ),
        ),
      ),
      null,
      null,
    );
    final categories = ref.watch(deadlineCategoriesProvider).value ?? const IListConst<DeadlineCategoryInfo>([]);
    final visible = categories.where((category) => !category.hidden).toList();
    final initial = _initialCategory(deadline, scan?.type, categories);
    final picked = useState<DeadlineCategoryInfo?>(null);
    final category = switch (picked.value) {
      final chosen? => visible.where((category) => category.isSameAs(chosen)).firstOrNull ?? initial,
      null => initial,
    };
    final due = useState(deadline == null ? scan?.due ?? today() : readDay(deadline.dueOn));
    final whose = useState<UuidValue?>(deadline?.memberId);
    final repeat = useState(deadline?.repeat ?? DeadlineRepeat.yearly);
    final pending = useState<List<PendingAttachment>>([?photo?.file]);
    final repository = ref.watch(deadlinesRepositoryProvider.notifier);
    final review = useAiReview(ref);
    // The categories on screen now, for the assistant's answer that comes later.
    final shown = useRef(visible)..value = visible;

    void pickCategory(DeadlineCategoryInfo value) {
      final title = form.titleControl.value?.trim() ?? "";
      final scanned = scan?.type;
      // The name filled in so far: the category's, or the scanned type's before the categories loaded.
      final previous = {?category?.name, if (deadline == null && scanned != null) deadlineTypeName(scanned)};
      if (title.isEmpty || previous.contains(title)) form.titleControl.value = value.name;
      picked.value = value;
    }

    Future<void> save() async {
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      final notes = form.model.notes.trim();
      final row =
          (deadline ??
                  Deadline(
                    title: "",
                    type: category?.type ?? DeadlineType.other,
                    dueOn: storeDay(due.value),
                    repeat: repeat.value,
                    createdAt: clock.now().toUtc(),
                  ))
              .copyWith(
                title: form.model.title.trim(),
                type: category?.type ?? deadline?.type ?? DeadlineType.other,
                dueOn: storeDay(due.value),
                memberId: whose.value,
                repeat: repeat.value,
                notes: notes.isEmpty ? null : notes,
              )
            ..categoryId = category?.id ?? (category == null ? deadline?.categoryId : null);
      final saved = await repository.save(row);
      final id = saved.id;
      if (id != null) {
        await ref
            .read(attachmentWriterProvider.notifier)
            .addPending(kind: AttachmentOwner.deadline, ownerId: id, pending: pending.value);
        if (inbox case final message?) {
          await ref.read(inboxActionsProvider.notifier).markSaved(message, kind: AttachmentOwner.deadline, savedId: id);
        }
      }
      if (context.mounted) Navigator.of(context).pop();
    }

    final saveOnce = useSingleRun(save);

    useEffect(() {
      final (photo, scan) = (this.photo, this.scan);
      if (photo == null || scan == null) return null;
      final scannedDue = due.value;
      review.start((reviewer) async {
        final ai = await reviewDocument(reviewer, photo, scan);
        if (ai == null) return null;
        return [
          reviewField<DeadlineType>(
            key: "type",
            label: t.typeLabel,
            rules: scan.type,
            ai: ai.type,
            show: deadlineTypeName,
            put: (value) {
              final match = value == null
                  ? null
                  : shown.value.where((category) => category.kind == canonicalDeadlineKind(value)).firstOrNull;
              if (match == null) {
                picked.value = null;
              } else {
                pickCategory(match);
              }
            },
            current: () => picked.value?.type ?? scan.type,
          ),
          reviewField<DateTime>(
            key: "due",
            label: t.dueLabel,
            rules: scan.due,
            ai: ai.due,
            show: formatDay,
            put: (value) => due.value = value ?? scannedDue,
            current: () => scan.due == null && sameDay(due.value, scannedDue) ? null : due.value,
            same: sameDay,
          ),
        ];
      });
      return null;
    }, const []);

    final me = household?.me;
    return AppSheetBody(
      footer: AppButton(label: context.t.common.save, expand: true, onPressed: () => unawaited(saveOnce())),
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            AiReviewCard(running: review.running, fields: review.fields, usingAi: review.usingAi, onPick: review.pick),
            Text(t.typeLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            _CategoryChips(categories: visible, selected: category, onPick: pickCategory),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(formControl: form.titleControl, label: t.titleLabel, hint: t.titleHint),
            const Gap(AppSpacing.md),
            Text(t.dueLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              children: [
                AppChip(
                  label: formatDay(due.value),
                  icon: AppIcons.calendarBlank,
                  selected: true,
                  onTap: () => unawaited(
                    showAppDatePicker(context, initial: due.value).then((day) {
                      if (day != null) due.value = day;
                    }),
                  ),
                ),
              ],
            ),
            const Gap(AppSpacing.md),
            Text(t.whoLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                AppChip(
                  label: context.t.common.shared,
                  icon: AppIcons.users,
                  selected: whose.value == null,
                  onTap: () => whose.value = null,
                ),
                if (me != null)
                  AppChip(label: me.name, selected: whose.value == me.id, onTap: () => whose.value = me.id),
                for (final other in household?.others ?? const IListConst<Member>([]))
                  AppChip(label: other.name, selected: whose.value == other.id, onTap: () => whose.value = other.id),
              ],
            ),
            const Gap(AppSpacing.md),
            Text(t.repeatLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final value in DeadlineRepeat.values)
                  AppChip(
                    label: deadlineRepeatName(value),
                    selected: repeat.value == value,
                    onTap: () => repeat.value = value,
                  ),
              ],
            ),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(
              formControl: form.notesControl,
              label: t.notesLabel,
              hint: t.notesHint,
              maxLines: 3,
              minLines: 1,
            ),
            const Gap(AppSpacing.md),
            RecordAttachments(
              kind: AttachmentOwner.deadline,
              ownerId: deadline?.id ?? inbox?.id,
              pending: pending.value,
              onAddPending: (file) => pending.value = [...pending.value, file],
              onRemovePending: (file) => pending.value = [...pending.value]..remove(file),
            ),
            if (deadline != null) ...[
              const Gap(AppSpacing.sm),
              AppButton(
                label: context.t.common.delete,
                icon: AppIcons.trash,
                variant: AppButtonVariant.text,
                expand: true,
                onPressed: () {
                  Navigator.of(context).pop();
                  unawaited(repository.delete(deadline).then((files) => onDeleted(deadline, files)));
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The category of the deadline being edited, the one a scanned type goes to, or the first one.
DeadlineCategoryInfo? _initialCategory(
  Deadline? deadline,
  DeadlineType? scanned,
  IList<DeadlineCategoryInfo> categories,
) {
  final visible = categories.where((category) => !category.hidden);
  return switch ((deadline, scanned)) {
        (final Deadline existing, _) => deadlineCategoryOf(existing, categories),
        (null, final DeadlineType type) =>
          visible.where((category) => category.kind == canonicalDeadlineKind(type)).firstOrNull,
        _ => null,
      } ??
      visible.firstOrNull;
}

/// The categories to pick from, and a chip to edit them.
class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.categories, required this.selected, required this.onPick});

  final List<DeadlineCategoryInfo> categories;
  final DeadlineCategoryInfo? selected;
  final ValueChanged<DeadlineCategoryInfo> onPick;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      for (final value in categories)
        AppChip(
          label: value.name,
          icon: deadlineIcon(value.icon),
          selected: selected?.isSameAs(value) ?? false,
          onTap: () => onPick(value),
        ),
      AppChip(
        label: context.t.deadlines.sheet.editCategories,
        icon: AppIcons.pencilSimple,
        selected: false,
        onTap: () => unawaited(
          showAppSheet<void>(
            context,
            title: context.t.deadlines.categories.title,
            builder: (_) => const DeadlineCategoriesSheet(),
          ),
        ),
      ),
    ],
  );
}
