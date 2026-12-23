import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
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
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/recurrence.dart";
import "../../../utils/window_size.dart";
import "../../../widgets/app_choice_picker.dart";
import "../../../widgets/sliver_error_view.dart";
import "../api/events_repository.dart";
import "../api/tasks_repository.dart";
import "../models/agenda_entry.dart";
import "../utils/agenda.dart";
import "../utils/month.dart";
import "agenda_row.dart";
import "month_grid.dart";
import "week_strip.dart";

/// A week strip over the day's agenda, or the whole month as a grid.
enum _View { week, month }

/// The week strip or the month grid, and the agenda of the picked day.
class AgendaSection extends HookConsumerWidget {
  const AgendaSection({
    required this.day,
    required this.onDay,
    required this.onOpenEvent,
    required this.onOpenTask,
    required this.onOpenDeadlines,
    required this.onOpenMedicine,
    super.key,
  });

  final DateTime day;
  final ValueChanged<DateTime> onDay;
  final ValueChanged<CalendarEvent> onOpenEvent;
  final ValueChanged<Task> onOpenTask;
  final VoidCallback onOpenDeadlines;
  final VoidCallback onOpenMedicine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.calendar;
    // A big window has room for the whole month from the start.
    final view = useState(context.windowSize == WindowSize.wide ? _View.month : _View.week);
    final household = ref.watch(householdStateProvider).value;
    final events = ref.watch(eventsRepositoryProvider);
    final tasks = ref.watch(tasksRepositoryProvider).value?.tasks ?? const IListConst<Task>([]);
    final deadlines = ref.watch(activeDeadlinesProvider).value ?? const IListConst<Deadline>([]);
    final medicines = ref.watch(medicinesProvider).value ?? const IListConst<Medicine>([]);
    final shownDays = switch (view.value) {
      _View.week => [for (var index = 0; index < DateTime.daysPerWeek; index++) addDays(startOfWeek(day), index)],
      _View.month => monthGridDays(day),
    };
    final allEvents = expandEvents(
      events.value ?? const IListConst<CalendarEvent>([]),
      addDays(shownDays.first, -CalendarConfig.expandBefore),
      addDays(shownDays.last, 1),
    );
    final agenda = agendaFor(day, allEvents, tasks, deadlines: deadlines, medicines: medicines);
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: _DayPicker(
            view: view.value,
            selected: day,
            events: allEvents,
            tasks: tasks,
            deadlines: deadlines,
            medicines: medicines,
            household: household,
            onView: (value) => view.value = value,
            onSelect: onDay,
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
                    day: day,
                    household: household,
                    onTap: () => switch (entry) {
                      AgendaEvent(:final event) => event.busyOnly ? null : onOpenEvent(event),
                      AgendaDeadline() => onOpenDeadlines(),
                      AgendaMedicine() => onOpenMedicine(),
                      AgendaTask(:final task) => onOpenTask(task),
                    },
                  ),
                ),
            ],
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
