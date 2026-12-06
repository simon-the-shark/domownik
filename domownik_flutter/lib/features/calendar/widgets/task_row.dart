import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_checkbox.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/pressable.dart";
import "../utils/task_labels.dart";

/// A task: checkbox, title, due / repeat, "Biorę to" on shared tasks, and a waiting request if there is one.
class TaskRow extends StatelessWidget {
  const TaskRow({
    required this.task,
    required this.household,
    required this.pending,
    required this.onChecked,
    required this.onTap,
    required this.onTake,
    super.key,
  });

  final Task task;
  final HouseholdState? household;

  /// A request of mine waiting for the list owner, if any.
  final TaskSuggestion? pending;
  final ValueChanged<bool> onChecked;
  final VoidCallback onTap;

  /// Shown as "Biorę to"; null on lists that already have an owner.
  final VoidCallback? onTake;

  @override
  Widget build(BuildContext context) {
    final t = context.t.calendar.tasks;
    final c = context.appColors;
    final done = task.doneAt != null;
    final owner = household?.memberById(task.ownerId);
    final details = [
      ?dueLabel(task),
      if (task.repeat != TaskRepeat.none) repeatLabel(task.repeat, task.dueOn),
      if (done ? household?.memberById(task.doneBy) : null case final member?) t.doneBy(name: member.name),
    ].join(" · ");
    final pending = this.pending;
    final onTake = this.onTake;
    return Pressable(
      onTap: onTap,
      shape: AppShapes.rounded(AppRadius.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: Row(
            children: [
              AppCheckbox(value: done, onChanged: onChecked, semanticLabel: task.title),
              const Gap(AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: done
                          ? context.typo.body.copyWith(color: c.inkMuted, decoration: TextDecoration.lineThrough)
                          : context.typo.bodyStrong,
                    ),
                    if (details.isNotEmpty) Text(details, style: context.typo.secondary),
                    if (pending != null && owner != null)
                      Text(switch (pending.kind) {
                        TaskSuggestionKind.complete => t.pending.complete(name: owner.name),
                        TaskSuggestionKind.delete => t.pending.delete(name: owner.name),
                        TaskSuggestionKind.moveToShared => t.pending.moveToShared(name: owner.name),
                      }, style: context.typo.secondary.copyWith(color: c.onWarningSoft)),
                  ],
                ),
              ),
              if (onTake != null && !done) ...[
                const Gap(AppSpacing.sm),
                AppButton(label: t.take, size: AppButtonSize.small, variant: AppButtonVariant.soft, onPressed: onTake),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
