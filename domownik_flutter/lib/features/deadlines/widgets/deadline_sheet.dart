import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/deadline_category_info.dart";
import "../../../models/pending_attachment.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/deadline_labels.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/date_chip_field.dart";
import "../../../widgets/member_picker.dart";
import "../../../widgets/photo_reading_card.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../../../widgets/record_attachments.dart";
import "../api/deadlines_repository.dart";
import "../hooks/use_deadline_form.dart";
import "../hooks/use_document_photo.dart";
import "../utils/deadline_repeat_name.dart";
import "deadline_categories_sheet.dart";

/// Add or edit a deadline. Picking a category fills in the name while it is still empty or the previous category's
/// name, and how often it comes back until the person picks that.
class DeadlineSheet extends HookConsumerWidget {
  const DeadlineSheet({
    required this.deadline,
    required this.onDeleted,
    required this.onToggleDone,
    this.photo,
    this.inbox,
    super.key,
  });

  final Deadline? deadline;

  /// A document photo taken for a new deadline (the camera button): fills the form and is attached on save.
  final PendingAttachment? photo;

  /// The household e-mail message a new deadline is made from; its files move to the deadline on save.
  final InboxDocument? inbox;
  final void Function(Deadline deadline, List<Attachment> files) onDeleted;

  /// The open deadline was dealt with, or a done one is put back.
  final ValueChanged<Deadline> onToggleDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.deadlines.sheet;
    final deadline = this.deadline;
    void close() {
      if (context.mounted) Navigator.of(context).pop();
    }

    final editing = useDeadlineForm(ref, deadline: deadline, inbox: inbox, photo: photo, onSaved: close);
    final (:reader, :scan) = useDocumentPhoto(ref, editing, photo: photo);
    final household = ref.watch(householdStateProvider).value;
    final repository = ref.watch(deadlinesRepositoryProvider.notifier);
    final DeadlineEditing(:form, :due, :whose, :pending) = editing;

    return AppSheetBody(
      footer: AppButton(label: context.t.common.save, expand: true, onPressed: editing.save),
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            PhotoReadingCard(reading: reader.state, onRetry: reader.retry),
            if (deadline == null && scan != null) ...[
              AppButton(
                label: t.scan,
                icon: AppIcons.camera,
                variant: AppButtonVariant.soft,
                expand: true,
                onPressed: scan,
              ),
              const Gap(AppSpacing.md),
            ],
            Text(t.typeLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            _CategoryChips(categories: editing.categories, selected: editing.category, onPick: editing.pickCategory),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(formControl: form.titleControl, label: t.titleLabel, hint: t.titleHint),
            const Gap(AppSpacing.md),
            DateChipField(label: t.dueLabel, day: due.value, onChanged: (day) => due.value = day),
            const Gap(AppSpacing.md),
            Text(t.whoLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            MemberPicker(household: household, selected: whose.value, onSelected: (value) => whose.value = value),
            const Gap(AppSpacing.md),
            Text(t.repeatLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            _RepeatChips(selected: editing.repeat, onPick: editing.pickRepeat),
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
              const Gap(AppSpacing.md),
              AppButton(
                label: deadline.doneAt == null ? context.t.deadlines.done : t.reopen,
                icon: deadline.doneAt == null ? AppIcons.check : AppIcons.arrowCounterClockwise,
                variant: AppButtonVariant.soft,
                expand: true,
                onPressed: () {
                  close();
                  onToggleDone(deadline);
                },
              ),
              const Gap(AppSpacing.sm),
              AppButton(
                label: context.t.common.delete,
                icon: AppIcons.trash,
                variant: AppButtonVariant.text,
                expand: true,
                onPressed: () {
                  close();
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

/// How often the deadline comes back.
class _RepeatChips extends StatelessWidget {
  const _RepeatChips({required this.selected, required this.onPick});

  final DeadlineRepeat selected;
  final ValueChanged<DeadlineRepeat> onPick;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    children: [
      for (final repeat in DeadlineRepeat.values)
        AppChip(label: deadlineRepeatName(repeat), selected: selected == repeat, onTap: () => onPick(repeat)),
    ],
  );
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
