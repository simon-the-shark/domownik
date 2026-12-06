import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";

/// Tasks on one list (owner null = shared): open ones by due date, then those done within the last day.
List<Task> tasksOnList(Iterable<Task> tasks, UuidValue? ownerId) {
  final cutoff = clock.now().toUtc().subtract(_keepDone);
  final list = tasks.where((task) => task.ownerId == ownerId).toList();
  final open = list.where((task) => task.doneAt == null).toList()
    ..sort((a, b) {
      final (dueA, dueB) = (a.dueOn, b.dueOn);
      if (dueA == null && dueB == null) return a.createdAt.compareTo(b.createdAt);
      if (dueA == null) return 1;
      if (dueB == null) return -1;
      return dueA.compareTo(dueB);
    });
  final done = list.where((task) => task.doneAt?.isAfter(cutoff) ?? false).toList()
    ..sort((a, b) => b.doneAt!.compareTo(a.doneAt!));
  return [...open, ...done];
}

/// Checked tasks disappear from the list after a day; the history stays in the database.
const _keepDone = Duration(days: 1);
