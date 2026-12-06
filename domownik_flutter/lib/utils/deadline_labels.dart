import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";

import "../i18n/strings.g.dart";
import "../theme/app_icons.dart";

/// Name of a deadline type ("OC i AC", "Przegląd auta"). Shared: the calendar and Dziś show deadlines too.
String deadlineTypeName(DeadlineType type) {
  final names = t.common.deadlineTypes;
  return switch (type) {
    DeadlineType.carInsurance => names.carInsurance,
    DeadlineType.carInspection => names.carInspection,
    DeadlineType.idCard => names.idCard,
    DeadlineType.passport => names.passport,
    DeadlineType.drivingLicence => names.drivingLicence,
    DeadlineType.warranty => names.warranty,
    DeadlineType.lease => names.lease,
    DeadlineType.internetPhone => names.internetPhone,
    DeadlineType.medicalCheck => names.medicalCheck,
    DeadlineType.subscription => names.subscription,
    DeadlineType.invoice => names.invoice,
    DeadlineType.other => names.other,
  };
}

IconData deadlineTypeIcon(DeadlineType type) => switch (type) {
  DeadlineType.carInsurance => AppIcons.shieldCheck,
  DeadlineType.carInspection => AppIcons.wrench,
  DeadlineType.idCard || DeadlineType.drivingLicence => AppIcons.creditCard,
  DeadlineType.passport => AppIcons.globe,
  DeadlineType.warranty => AppIcons.receipt,
  DeadlineType.lease => AppIcons.house,
  DeadlineType.internetPhone => AppIcons.lightning,
  DeadlineType.medicalCheck => AppIcons.firstAidKit,
  DeadlineType.subscription => AppIcons.repeat,
  DeadlineType.invoice => AppIcons.fileText,
  DeadlineType.other => AppIcons.calendarCheck,
};

/// Days at or under which a deadline gets the warning badge (docs/design/design-system.md → progi).
const deadlineWarningDays = 7;
