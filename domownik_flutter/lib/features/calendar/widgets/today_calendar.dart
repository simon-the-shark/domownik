import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/calendar_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/active_deadlines_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/medicines_provider.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/recurrence.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/events_repository.dart";
import "../api/tasks_repository.dart";
import "../models/tasks_data.dart";
import "../utils/agenda.dart";
import "agenda_row.dart";
import "task_row.dart";

/// For Dziś: today's events and deadlines, and the tasks due today (or late, or done today).
class TodayCalendar extends ConsumerWidget {
  const TodayCalendar({required this.onOpenCalendar, super.key});

  final VoidCallback onOpenCalendar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.calendar;
    final household = ref.watch(householdStateProvider).value;
    final events = ref.watch(eventsRepositoryProvider).value ?? const IListConst<CalendarEvent>([]);
    final data = ref.watch(tasksRepositoryProvider).value ?? const TasksData();
    final deadlines = ref.watch(activeDeadlinesProvider).value ?? const IListConst<Deadline>([]);
    final medicines = ref.watch(medicinesProvider).value ?? const IListConst<Medicine>([]);
    final repository = ref.watch(tasksRepositoryProvider.notifier);
    final day = today();
    final expanded = expandEvents(events, addDays(day, -CalendarConfig.expandBefore), addDays(day, 1));
    final agenda = agendaFor(day, expanded, const [], deadlines: deadlines, medicines: medicines);
    final tasks = todayTasks(data.tasks, day);
    final done = tasks.where((task) => task.doneAt != null).length;

    /// Checking off someone else's task went to its owner as a request.
    void requestSent(Task task) {
      final owner = household?.memberById(task.ownerId);
      if (owner == null || !context.mounted) return;
      showUndoSnackbar(context, message: t.tasks.requestSent(name: owner.name));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text(t.today.title, style: context.typo.section)),
                  AppButton(
                    label: t.today.week,
                    variant: AppButtonVariant.text,
                    size: AppButtonSize.small,
                    onPressed: onOpenCalendar,
                  ),
                ],
              ),
              const Gap(AppSpacing.xs),
              if (agenda.isEmpty)
                Text(t.nothingThisDay, style: context.typo.secondary)
              else
                for (final entry in agenda)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: AgendaRow(entry: entry, day: day, household: household, onTap: onOpenCalendar),
                  ),
            ],
          ),
        ),
        if (tasks.isNotEmpty) ...[
          const Gap(AppSpacing.md),
          AppCard(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.xs),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(t.today.tasksTitle, style: context.typo.section)),
                    Text(
                      t.today.tasksCount(done: done, all: tasks.length),
                      style: context.typo.secondary,
                    ),
                  ],
                ),
                for (final task in tasks)
                  TaskRow(
                    key: ValueKey(task.id),
                    task: task,
                    household: household,
                    pending: switch (data.suggestionFor(task)) {
                      final suggestion? when suggestion.requestedBy == household?.me?.id => suggestion,
                      _ => null,
                    },
                    onChecked: (checked) => unawaited(
                      checked
                          ? repository.complete(task).then((requested) => requested ? requestSent(task) : null)
                          : repository.reopen(task),
                    ),
                    onTap: onOpenCalendar,
                    onTake: null,
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// Open tasks due today or earlier, and the ones done today, open first.
List<Task> todayTasks(Iterable<Task> tasks, DateTime day) => [
  for (final task in tasks)
    if (task.doneAt == null && task.dueOn != null && !readDay(task.dueOn!).isAfter(day)) task,
  for (final task in tasks)
    if (task.doneAt case final doneAt? when isSameDay(dateOnly(doneAt.toLocal()), day)) task,
];
