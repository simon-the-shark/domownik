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
import "../../../providers/active_deadlines_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/medicines_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/recurrence.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_choice_picker.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/app_text_field.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/sliver_error_view.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/events_repository.dart";
import "../api/tasks_repository.dart";
import "../models/agenda_entry.dart";
import "../models/tasks_data.dart";
import "../utils/agenda.dart";
import "../utils/month.dart";
import "../utils/task_lists.dart";
import "../widgets/agenda_row.dart";
import "../widgets/event_sheet.dart";
import "../widgets/month_grid.dart";
import "../widgets/task_row.dart";
import "../widgets/task_sheet.dart";
import "../widgets/week_strip.dart";

/// The task list on screen: mine, another person's (`owner`) or the shared one. A record, so it compares by value.
typedef _TaskList = ({_ListKind kind, UuidValue? owner});

enum _ListKind { mine, person, shared }

const _TaskList _mine = (kind: _ListKind.mine, owner: null);
const _TaskList _shared = (kind: _ListKind.shared, owner: null);

/// A week strip over the day's agenda, or the whole month as a grid.
enum _View { week, month }

/// The week (or the month) with both people's events and the "Dom" calendar, and the three task lists.
class CalendarScreen extends HookConsumerWidget {
  const CalendarScreen({
    required this.onOpenDeadlines,
    required this.onOpenMedicine,
    required this.onCamera,
    required this.onPlanTrip,
    super.key,
  });

  final VoidCallback onOpenDeadlines;
  final VoidCallback onOpenMedicine;

  /// The camera button in the header: one photo, then the form for what it shows.
  final VoidCallback onCamera;

  /// "Spakuj się na ten wyjazd" in an event that looks like a trip: plans it (by event id) in the trips feature.
  final ValueChanged<String> onPlanTrip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.calendar;
    final day = useState(today());
    final view = useState(_View.week);
    final list = useState(_mine);
    final quickAdd = useTextEditingController();
    final household = ref.watch(householdStateProvider).value;
    final events = ref.watch(eventsRepositoryProvider);
    final tasks = ref.watch(tasksRepositoryProvider);
    final deadlines = ref.watch(activeDeadlinesProvider).value ?? const IListConst<Deadline>([]);
    final medicines = ref.watch(medicinesProvider).value ?? const IListConst<Medicine>([]);
    final data = tasks.value ?? const TasksData();
    final me = household?.me;
    final tasksRepository = ref.watch(tasksRepositoryProvider.notifier);
    final eventsRepository = ref.watch(eventsRepositoryProvider.notifier);

    UuidValue? ownerOf(_TaskList value) => switch (value.kind) {
      _ListKind.mine => me?.id,
      _ListKind.person => value.owner,
      _ListKind.shared => null,
    };

    /// A change to someone else's task went to its owner as a request.
    void requestSent(Task task) {
      final owner = household?.memberById(task.ownerId);
      if (owner == null || !context.mounted) return;
      showUndoSnackbar(context, message: t.tasks.requestSent(name: owner.name));
    }

    Future<void> openEvent(CalendarEvent? event) async {
      final household = await ref.read(householdStateProvider.future);
      if (!context.mounted) return;
      await showAppSheet<void>(
        context,
        title: event == null ? t.event.newTitle : t.event.editTitle,
        builder: (_) => EventSheet(
          event: event,
          onPlanTrip: onPlanTrip,
          day: day.value,
          household: household,
          onDeleted: (deleted) {
            if (!context.mounted) return;
            showUndoSnackbar(
              context,
              message: context.t.common.deleted(name: deleted.title),
              onUndo: () => unawaited(eventsRepository.restore(deleted)),
            );
          },
          onSkipped: (skipped, occurrence) {
            if (!context.mounted) return;
            showUndoSnackbar(
              context,
              message: context.t.common.deleted(name: occurrence.title),
              onUndo: () => unawaited(eventsRepository.undoSkip(skipped, occurrence)),
            );
          },
        ),
      );
    }

    void openTask(Task task) => unawaited(
      showAppSheet<void>(
        context,
        title: t.tasks.sheet.title,
        builder: (_) => TaskSheet(
          task: task,
          household: household,
          onResult: (task, {required deleted, required requested}) {
            if (requested) return requestSent(task);
            if (!deleted || !context.mounted) return;
            showUndoSnackbar(
              context,
              message: context.t.common.deleted(name: task.title),
              onUndo: () => unawaited(tasksRepository.restore(task)),
            );
          },
        ),
      ),
    );

    void addTask(String text) {
      if (text.trim().isEmpty) return;
      quickAdd.clear();
      unawaited(tasksRepository.add(title: text, ownerId: ownerOf(list.value)));
    }

    final shownDays = switch (view.value) {
      _View.week => [for (var index = 0; index < DateTime.daysPerWeek; index++) addDays(startOfWeek(day.value), index)],
      _View.month => monthGridDays(day.value),
    };
    final allEvents = expandEvents(
      events.value ?? const IListConst<CalendarEvent>([]),
      addDays(shownDays.first, -CalendarConfig.expandBefore),
      addDays(shownDays.last, 1),
    );
    final agenda = agendaFor(day.value, allEvents, data.tasks, deadlines: deadlines, medicines: medicines);
    final requests = [
      for (final suggestion in data.openSuggestions)
        if (data.tasks.where((task) => task.id == suggestion.taskId).firstOrNull case final task?
            when task.ownerId == me?.id && suggestion.requestedBy != me?.id)
          (suggestion, task),
    ];
    final visibleTasks = tasksOnList(data.tasks, ownerOf(list.value));
    final doneTasks = doneTasksOnList(data.tasks, ownerOf(list.value));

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
            ? tasksRepository.complete(task).then((requested) => requested ? requestSent(task) : null)
            : tasksRepository.reopen(task),
      ),
      onTap: () => openTask(task),
      onTake: task.ownerId == null ? () => unawaited(tasksRepository.take(task)) : null,
    );

    return AppScreen(
      title: t.title,
      subtitle: t.subtitle(
        monthYear: formatMonthYear(day.value),
        week: context.t.common.dates.week(n: isoWeek(day.value)),
      ),
      trailing: [
        AppIconButton(icon: AppIcons.calendarPlus, tooltip: t.addEvent, onPressed: () => unawaited(openEvent(null))),
        AppIconButton(icon: AppIcons.camera, tooltip: context.t.common.camera, onPressed: onCamera, filled: true),
      ],
      slivers: [
        SliverToBoxAdapter(
          child: _DayPicker(
            view: view.value,
            selected: day.value,
            events: allEvents,
            tasks: data.tasks,
            deadlines: deadlines,
            medicines: medicines,
            household: household,
            onView: (value) => view.value = value,
            onSelect: (value) => day.value = value,
          ),
        ),
        const SliverGap(AppSpacing.md),
        if (events case AsyncError(:final error, :final stackTrace))
          SliverErrorView(error, stackTrace: stackTrace)
        else if (agenda.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Text(t.nothingThisDay, style: context.typo.secondary, textAlign: TextAlign.center),
            ),
          )
        else
          SliverList.list(
            children: [
              for (final entry in agenda)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: AgendaRow(
                    entry: entry,
                    day: day.value,
                    household: household,
                    onTap: () => switch (entry) {
                      AgendaEvent(:final event) => event.busyOnly ? null : openEvent(event),
                      AgendaDeadline() => onOpenDeadlines(),
                      AgendaMedicine() => onOpenMedicine(),
                      AgendaTask(:final task) => openTask(task),
                    },
                  ),
                ),
            ],
          ),
        const SliverGap(AppSpacing.xl),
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

/// The week strip or the month grid, under the switch between them.
class _DayPicker extends StatelessWidget {
  const _DayPicker({
    required this.view,
    required this.selected,
    required this.events,
    required this.tasks,
    required this.deadlines,
    required this.medicines,
    required this.household,
    required this.onView,
    required this.onSelect,
  });

  final _View view;
  final DateTime selected;
  final List<CalendarEvent> events;
  final IList<Task> tasks;
  final IList<Deadline> deadlines;
  final IList<Medicine> medicines;
  final HouseholdState? household;
  final ValueChanged<_View> onView;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.t.calendar;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppChoicePicker(
          segments: [(_View.week, t.view.week), (_View.month, t.view.month)],
          selected: view,
          onChanged: onView,
        ),
        const Gap(AppSpacing.sm),
        switch (view) {
          _View.week => WeekStrip(
            selected: selected,
            busyDays: busyDays(events, tasks, deadlines: deadlines, medicines: medicines),
            onSelect: onSelect,
          ),
          _View.month => MonthGrid(
            selected: selected,
            entriesOf: (day) => agendaFor(day, events, tasks, deadlines: deadlines, medicines: medicines),
            household: household,
            onSelect: onSelect,
          ),
        },
      ],
    );
  }
}

/// The open tasks of a list (or an empty state), then the ones checked lately.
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
      if (done.isNotEmpty) ...[
        const Gap(AppSpacing.sm),
        _DoneTasks(children: [for (final task in done) row(task)]),
      ],
    ],
  );
}

/// Tasks checked lately, folded under "Zrobione (n)": a checked task leaves the list at once, here it can be unchecked.
class _DoneTasks extends HookWidget {
  const _DoneTasks({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final open = useState(false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppButton(
            label: context.t.calendar.tasks.doneCount(n: children.length),
            icon: open.value ? AppIcons.caretUp : AppIcons.caretDown,
            variant: AppButtonVariant.text,
            size: AppButtonSize.small,
            onPressed: () => open.value = !open.value,
          ),
        ),
        if (open.value)
          AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
            child: Column(children: children),
          ),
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
