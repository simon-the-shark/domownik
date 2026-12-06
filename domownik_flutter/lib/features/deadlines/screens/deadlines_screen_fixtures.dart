import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";

/// Fake deadlines rendered under the skeleton while the real ones load.
List<Deadline> get deadlinesScreenFixture {
  final now = clock.now().toUtc();
  return [
    for (final (index, title) in ["OC i AC auta", "Przegląd auta", "Paszport"].indexed)
      Deadline(
        title: title,
        type: DeadlineType.other,
        dueOn: DateTime.utc(now.year, now.month, now.day + index * 20),
        repeat: DeadlineRepeat.yearly,
        createdAt: now,
      ),
  ];
}
