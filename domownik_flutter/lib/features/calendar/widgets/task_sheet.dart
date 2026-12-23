import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/blank_to_null.dart";
import "../../../utils/dates.dart";
import "../../../utils/validate_form.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/date_chip_field.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../api/tasks_repository.dart";
import "../models/task_form.dart";
import "../utils/task_labels.dart";

/// Edit a task. On someone else's list, delete and "move to shared" become requests ([onResult] says which).
class TaskSheet extends HookConsumerWidget {
  const TaskSheet({required this.task, required this.household, required this.onResult, super.key});

  final Task task;
  final HouseholdState? household;

  /// Called after delete / move: (the task, whether it was only a request).
  final void Function(Task task, {required bool deleted, required bool requested}) onResult;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.calendar.tasks;
    final form = TaskFormForm(
      useFormGroup(() => TaskFormForm.formElements(TaskForm(title: task.title, notes: task.notes ?? "")), [task.id]),
      null,
      null,
    );
    final due = useState(task.dueOn == null ? null : readDay(task.dueOn!));
    final repeat = useState(task.repeat);
    final repository = ref.watch(tasksRepositoryProvider.notifier);
    final me = household?.me?.id;
    final editable = task.ownerId == null || task.ownerId == me;

    /// Stores what was changed in the form; false when something in it is wrong.
    Future<bool> store() async {
      if (!validateForm(form.form)) return false;
      final day = due.value;
      await repository.save(
        task.copyWith(
          title: form.model.title.trim(),
          notes: form.model.notes.blankToNull,
          dueOn: day == null ? null : storeDay(day),
          repeat: day == null ? TaskRepeat.none : repeat.value,
        ),
        before: task,
      );
      return true;
    }

    final save = useSave(() async {
      if (await store() && context.mounted) Navigator.of(context).pop();
    });

    // A day picked just before moving goes with the task, without "Zapisz" first.
    final moveToShared = useSave(() async {
      if (editable && !await store()) return;
      final requested = await repository.moveToShared(task);
      if (context.mounted) Navigator.of(context).pop();
      onResult(task, deleted: false, requested: requested);
    });

    void delete() {
      Navigator.of(context).pop();
      unawaited(repository.delete(task).then((requested) => onResult(task, deleted: true, requested: requested)));
    }

    return SingleChildScrollView(
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (editable) ...[
              ReactiveAppTextField<String>(formControl: form.titleControl, label: t.sheet.titleLabel),
              const Gap(AppSpacing.md),
              DateChipField(
                relative: true,
                label: t.sheet.dueLabel,
                day: due.value,
                onChanged: (value) => due.value = value,
                onClear: () => due.value = null,
              ),
              if (due.value != null) ...[
                const Gap(AppSpacing.md),
                Text(t.sheet.repeatLabel, style: context.typo.secondary),
                const Gap(AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final value in TaskRepeat.values)
                      AppChip(
                        label: repeatLabel(value, due.value == null ? null : storeDay(due.value!)),
                        selected: repeat.value == value,
                        onTap: () => repeat.value = value,
                      ),
                  ],
                ),
              ],
              const Gap(AppSpacing.md),
              ReactiveAppTextField<String>(
                formControl: form.notesControl,
                label: t.sheet.notesLabel,
                maxLines: 4,
                minLines: 2,
              ),
              const Gap(AppSpacing.lg),
              AppButton(label: context.t.common.save, expand: true, onPressed: save),
            ] else ...[
              Text(task.title, style: context.typo.title),
              if (task.notes case final notes?) ...[const Gap(AppSpacing.sm), Text(notes, style: context.typo.body)],
              const Gap(AppSpacing.md),
            ],
            if (task.doneAt != null && editable) ...[
              const Gap(AppSpacing.sm),
              AppButton(
                label: t.sheet.reopen,
                icon: AppIcons.arrowCounterClockwise,
                variant: AppButtonVariant.outlined,
                expand: true,
                onPressed: () {
                  Navigator.of(context).pop();
                  unawaited(repository.reopen(task));
                },
              ),
            ],
            if (task.ownerId != null) ...[
              const Gap(AppSpacing.sm),
              AppButton(
                label: t.sheet.moveToShared,
                icon: AppIcons.users,
                variant: AppButtonVariant.outlined,
                expand: true,
                onPressed: moveToShared,
              ),
            ],
            const Gap(AppSpacing.sm),
            AppButton(
              label: context.t.common.delete,
              icon: AppIcons.trash,
              variant: AppButtonVariant.text,
              expand: true,
              onPressed: delete,
            ),
          ],
        ),
      ),
    );
  }
}
