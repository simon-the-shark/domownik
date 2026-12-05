import "package:domownik_client/domownik_client.dart";

import "../../../i18n/strings.g.dart";
import "../../../utils/dates.dart";

typedef SeasonalTemplate = ({String title, DeadlineType type, DateTime dueOn});

/// The seasonal templates from the spec, each on its next date from today; repeated yearly.
List<SeasonalTemplate> seasonalTemplates() {
  final names = t.deadlines.templates;
  final now = today();
  DateTime next(int month, int day) {
    final thisYear = DateTime(now.year, month, day);
    final date = thisYear.isBefore(now) ? DateTime(now.year + 1, month, day) : thisYear;
    return storeDay(date);
  }

  final pitDue = next(4, 30);
  return [
    (title: names.tyresSpring, type: DeadlineType.other, dueOn: next(4, 1)),
    (title: names.tyresAutumn, type: DeadlineType.other, dueOn: next(11, 1)),
    (title: names.pit(year: pitDue.year - 1), type: DeadlineType.other, dueOn: pitDue),
    (title: names.radiators, type: DeadlineType.other, dueOn: next(10, 1)),
    (title: names.medicineCheck, type: DeadlineType.other, dueOn: next(3, 1)),
  ];
}
