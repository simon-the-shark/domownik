import "package:domownik_client/domownik_client.dart";

import "../../../i18n/strings.g.dart";

String deadlineRepeatName(DeadlineRepeat repeat) => switch (repeat) {
  DeadlineRepeat.once => t.deadlines.repeat.once,
  DeadlineRepeat.yearly => t.deadlines.repeat.yearly,
  DeadlineRepeat.everyTwoYears => t.deadlines.repeat.everyTwoYears,
};
