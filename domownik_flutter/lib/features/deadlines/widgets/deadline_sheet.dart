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
import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_single_run.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../models/pending_attachment.dart";
import "../../../providers/attachments_provider.dart";
import "../../../providers/inbox_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/deadline_labels.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_date_picker.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../../../widgets/record_attachments.dart";
import "../api/deadlines_repository.dart";
import "../models/deadline_form.dart";
import "../utils/deadline_repeat_name.dart";
import "../utils/document_text.dart";

/// Add or edit a deadline. Picking a type fills in the name while it is still empty or the previous type's name.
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

  /// The document photo itself (the camera button), attached to the new deadline on save.
  final PendingAttachment? photo;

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
    final type = useState(deadline?.type ?? scan?.type ?? DeadlineType.carInsurance);
    final due = useState(deadline == null ? scan?.due ?? today() : readDay(deadline.dueOn));
    final whose = useState<UuidValue?>(deadline?.memberId);
    final repeat = useState(deadline?.repeat ?? DeadlineRepeat.yearly);
    final pending = useState<List<PendingAttachment>>([?photo]);
    final repository = ref.watch(deadlinesRepositoryProvider.notifier);

    void pickType(DeadlineType value) {
      final title = form.titleControl.value?.trim() ?? "";
      if (title.isEmpty || title == deadlineTypeName(type.value)) {
        form.titleControl.value = deadlineTypeName(value);
      }
      type.value = value;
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
                    type: type.value,
                    dueOn: storeDay(due.value),
                    repeat: repeat.value,
                    createdAt: clock.now().toUtc(),
                  ))
              .copyWith(
                title: form.model.title.trim(),
                type: type.value,
                dueOn: storeDay(due.value),
                memberId: whose.value,
                repeat: repeat.value,
                notes: notes.isEmpty ? null : notes,
              );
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

    final me = household?.me;
    return SingleChildScrollView(
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(t.typeLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                for (final value in DeadlineType.values)
                  AppChip(
                    label: deadlineTypeName(value),
                    icon: deadlineTypeIcon(value),
                    selected: type.value == value,
                    onTap: () => pickType(value),
                  ),
              ],
            ),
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
            const Gap(AppSpacing.lg),
            AppButton(label: context.t.common.save, expand: true, onPressed: () => unawaited(saveOnce())),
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
