import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";

import "../../../config/calendar_config.dart";

/// Open tasks on one list (owner null = shared), by due date. A checked task leaves the list at once.
List<Task> tasksOnList(Iterable<Task> tasks, UuidValue? ownerId) =>
    tasks.where((task) => task.ownerId == ownerId && task.doneAt == null).toList()..sort((a, b) {
      final (dueA, dueB) = (a.dueOn, b.dueOn);
      if (dueA == null && dueB == null) return a.createdAt.compareTo(b.createdAt);
      if (dueA == null) return 1;
      if (dueB == null) return -1;
      return dueA.compareTo(dueB);
    });

/// The checked tasks of one list, newest first: the "Done" section, to uncheck one or look up when it was done.
List<Task> doneTasksOnList(Iterable<Task> tasks, UuidValue? ownerId) =>
    tasks.where((task) => task.ownerId == ownerId && task.doneAt != null).toList()
      ..sort((a, b) => b.doneAt!.compareTo(a.doneAt!));

/// How many of [done] were checked within [CalendarConfig.doneTasksKept]: shown first, the older ones on request.
int recentlyDoneCount(Iterable<Task> done) {
  final cutoff = clock.now().toUtc().subtract(CalendarConfig.doneTasksKept);
  return done.where((task) => task.doneAt?.isAfter(cutoff) ?? false).length;
}
