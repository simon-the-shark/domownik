import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_today.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/events_repository.dart";
import "../api/tasks_repository.dart";
import "../utils/tomojdom_meeting.dart";
import "../widgets/agenda_section.dart";
import "../widgets/event_sheet.dart";
import "../widgets/meeting_sheet.dart";
import "../widgets/task_sheet.dart";
import "../widgets/tasks_section.dart";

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
    final now = useToday();
    final day = useState(now);
    final previous = usePrevious(now);
    useEffect(() {
      // Midnight: the picked day moves along when it was today.
      if (previous != null && isSameDay(day.value, previous)) day.value = now;
      return null;
    }, [now]);
    final household = ref.watch(householdStateProvider).value;
    final tasksRepository = ref.watch(tasksRepositoryProvider.notifier);
    final eventsRepository = ref.watch(eventsRepositoryProvider.notifier);

    /// A change to someone else's task went to its owner as a request.
    void requestSent(Task task) {
      final owner = household?.memberById(task.ownerId);
      if (owner == null || !context.mounted) return;
      showUndoSnackbar(context, message: t.tasks.requestSent(name: owner.name));
    }

    void eventDeleted(CalendarEvent deleted, List<CalendarEvent> days) {
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: context.t.common.deleted(name: deleted.title),
        onUndo: () => unawaited(eventsRepository.restore(deleted, days: days)),
      );
    }

    Future<void> openEvent(CalendarEvent? event) async {
      if (event != null && isTomojdomMeeting(event)) {
        return showAppSheet<void>(
          context,
          title: t.meeting.title,
          builder: (_) => MeetingSheet(event: event, onDeleted: (deleted) => eventDeleted(deleted, const [])),
        );
      }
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
          onDeleted: eventDeleted,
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
        AgendaSection(
          day: day.value,
          onDay: (value) => day.value = value,
          onOpenEvent: (event) => unawaited(openEvent(event)),
          onOpenTask: openTask,
          onOpenDeadlines: onOpenDeadlines,
          onOpenMedicine: onOpenMedicine,
        ),
        const SliverGap(AppSpacing.xl),
      ],
      side: [TasksSection(onOpenTask: openTask, onRequestSent: requestSent)],
    );
  }
}
