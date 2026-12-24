import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/calendar_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_choice_picker.dart";
import "../../../widgets/app_text_field.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/sliver_error_view.dart";
import "../api/tasks_repository.dart";
import "../models/tasks_data.dart";
import "../utils/task_lists.dart";
import "task_row.dart";

/// The task list on screen: mine, another person's (`owner`) or the shared one. A record, so it compares by value.
typedef _TaskList = ({_ListKind kind, UuidValue? owner});

enum _ListKind { mine, person, shared }

const _TaskList _mine = (kind: _ListKind.mine, owner: null);
const _TaskList _shared = (kind: _ListKind.shared, owner: null);

/// The task lists: requests waiting for my answer, mine, another person's or the shared list, and adding a task to it.
class TasksSection extends HookConsumerWidget {
  const TasksSection({required this.onOpenTask, required this.onRequestSent, super.key});

  final ValueChanged<Task> onOpenTask;

  /// A change to someone else's task went to its owner as a request.
  final ValueChanged<Task> onRequestSent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.calendar;
    final list = useState(_mine);
    final quickAdd = useTextEditingController();
    final household = ref.watch(householdStateProvider).value;
    final me = household?.me;
    final tasks = ref.watch(tasksRepositoryProvider);
    final data = tasks.value ?? const TasksData();
    final tasksRepository = ref.watch(tasksRepositoryProvider.notifier);
    final ownerId = switch (list.value.kind) {
      _ListKind.mine => me?.id,
      _ListKind.person => list.value.owner,
      _ListKind.shared => null,
    };

    void addTask(String text) {
      if (text.trim().isEmpty) return;
      quickAdd.clear();
      unawaited(tasksRepository.add(title: text, ownerId: ownerId));
    }

    final requests = [
      for (final suggestion in data.openSuggestions)
        if (data.tasks.where((task) => task.id == suggestion.taskId).firstOrNull case final task?
            when task.ownerId == me?.id && suggestion.requestedBy != me?.id)
          (suggestion, task),
    ];
    final visibleTasks = tasksOnList(data.tasks, ownerId);
    final doneTasks = doneTasksOnList(data.tasks, ownerId);

    Widget taskRow(Task task) => TaskRow(
      key: ValueKey(task.id),
      task: task,
      household: household,
      pending: switch (data.suggestionFor(task)) {
        final suggestion? when suggestion.requestedBy == me?.id => suggestion,
        _ => null,
      },
      onChecked: (checked) => unawaited(
        checked
            ? tasksRepository.complete(task).then((requested) => requested ? onRequestSent(task) : null)
            : tasksRepository.reopen(task),
      ),
      onTap: () => onOpenTask(task),
      onTake: task.ownerId == null ? () => unawaited(tasksRepository.take(task)) : null,
    );

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(child: Text(t.tasks.title, style: context.typo.section)),
        const SliverGap(AppSpacing.sm),
        for (final (suggestion, task) in requests) ...[
          SliverToBoxAdapter(
            child: _RequestCard(
              suggestion: suggestion,
              task: task,
              household: household,
              onAnswer: (accept) => unawaited(tasksRepository.resolve(suggestion, accept: accept)),
            ),
          ),
          const SliverGap(AppSpacing.sm),
        ],
        SliverToBoxAdapter(
          child: AppChoicePicker(
            segments: [
              (_mine, t.tasks.mine),
              for (final other in household?.others ?? const IListConst<Member>([]))
                ((kind: _ListKind.person, owner: other.id), t.tasks.partner(name: other.name)),
              (_shared, t.tasks.shared),
            ],
            selected: list.value,
            onChanged: (value) => list.value = value,
          ),
        ),
        const SliverGap(AppSpacing.sm),
        SliverToBoxAdapter(
          child: AppTextField(
            controller: quickAdd,
            hint: t.tasks.addHint,
            textInputAction: TextInputAction.done,
            onSubmitted: addTask,
          ),
        ),
        const SliverGap(AppSpacing.sm),
        if (tasks case AsyncError(:final error, :final stackTrace))
          SliverErrorView(error, stackTrace: stackTrace)
        else
          SliverToBoxAdapter(
            child: _TaskSection(open: visibleTasks, done: doneTasks, row: taskRow),
          ),
      ],
    );
  }
}

/// The open tasks of a list (or an empty state), then the checked ones.
class _TaskSection extends StatelessWidget {
  const _TaskSection({required this.open, required this.done, required this.row});

  final List<Task> open;
  final List<Task> done;
  final Widget Function(Task task) row;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (open.isEmpty)
        EmptyState(message: context.t.calendar.tasks.empty, icon: AppIcons.listChecks)
      else
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
          child: Column(children: [for (final task in open) row(task)]),
        ),
      if (done.isNotEmpty) ...[const Gap(AppSpacing.sm), _DoneTasks(tasks: done, row: row)],
    ],
  );
}

/// Checked tasks, folded under "Zrobione (n)": a checked task leaves the list at once, here it can be unchecked. The
/// ones of the last days come first, older ones page by page.
class _DoneTasks extends HookWidget {
  const _DoneTasks({required this.tasks, required this.row});

  final List<Task> tasks;
  final Widget Function(Task task) row;

  @override
  Widget build(BuildContext context) {
    final t = context.t.calendar.tasks;
    final open = useState(false);
    final olderPages = useState(0);
    final recent = recentlyDoneCount(tasks);
    // With nothing done lately, opening the section shows the older ones at once.
    final shown = recent + (olderPages.value + (recent == 0 ? 1 : 0)) * CalendarConfig.olderTasksPage;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton(
            label: t.doneCount(n: tasks.length),
            icon: open.value ? AppIcons.caretUp : AppIcons.caretDown,
            variant: AppButtonVariant.text,
            size: AppButtonSize.small,
            onPressed: () => open.value = !open.value,
          ),
        ),
        if (open.value) ...[
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
            child: Column(children: [for (final task in tasks.take(shown)) row(task)]),
          ),
          if (shown < tasks.length)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                label: t.showOlder,
                variant: AppButtonVariant.text,
                size: AppButtonSize.small,
                onPressed: () => olderPages.value++,
              ),
            ),
        ],
      ],
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.suggestion, required this.task, required this.household, required this.onAnswer});

  final TaskSuggestion suggestion;
  final Task task;
  final HouseholdState? household;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final t = context.t.calendar.tasks;
    final c = context.appColors;
    final name = household?.memberById(suggestion.requestedBy)?.name ?? "";
    final message = switch (suggestion.kind) {
      TaskSuggestionKind.complete => t.request.complete(name: name, task: task.title),
      TaskSuggestionKind.delete => t.request.delete(name: name, task: task.title),
      TaskSuggestionKind.moveToShared => t.request.moveToShared(name: name, task: task.title),
    };
    return AppCard(
      color: c.warningSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(message, style: context.typo.body.copyWith(color: c.onWarningSoft)),
          const Gap(AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  label: t.reject,
                  variant: AppButtonVariant.outlined,
                  size: AppButtonSize.small,
                  onPressed: () => onAnswer(false),
                ),
              ),
              const Gap(AppSpacing.sm),
              Expanded(
                child: AppButton(label: t.accept, size: AppButtonSize.small, onPressed: () => onAnswer(true)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
