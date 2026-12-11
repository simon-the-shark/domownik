import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";

import "../i18n/strings.g.dart";
import "../models/deadline_category_info.dart";
import "../theme/app_icons.dart";

/// Built-in name of a deadline type ("Ubezpieczenia", "Przegląd auta"). The ID card, passport and driving licence
/// share one category.
String deadlineTypeName(DeadlineType type) {
  final names = t.common.deadlineTypes;
  return switch (canonicalDeadlineKind(type)) {
    DeadlineType.carInsurance => names.carInsurance,
    DeadlineType.carInspection => names.carInspection,
    DeadlineType.idCard || DeadlineType.passport || DeadlineType.drivingLicence => names.idCard,
    DeadlineType.warranty => names.warranty,
    DeadlineType.lease => names.lease,
    DeadlineType.internetPhone => names.internetPhone,
    DeadlineType.medicalCheck => names.medicalCheck,
    DeadlineType.subscription => names.subscription,
    DeadlineType.invoice => names.invoice,
    DeadlineType.other => names.other,
  };
}

/// The built-in category a type belongs to: the identity documents are one category.
DeadlineType canonicalDeadlineKind(DeadlineType type) => switch (type) {
  DeadlineType.passport || DeadlineType.drivingLicence => DeadlineType.idCard,
  _ => type,
};

/// Built-in categories in their default order.
const builtInDeadlineKinds = [
  DeadlineType.carInsurance,
  DeadlineType.carInspection,
  DeadlineType.idCard,
  DeadlineType.warranty,
  DeadlineType.lease,
  DeadlineType.internetPhone,
  DeadlineType.medicalCheck,
  DeadlineType.subscription,
  DeadlineType.invoice,
  DeadlineType.other,
];

/// Icons a category can have, by the key stored in `DeadlineCategory.icon`, in the order the picker shows them.
final deadlineCategoryIcons = IMap<String, IconData>.fromEntries(const [
  MapEntry("shieldCheck", AppIcons.shieldCheck),
  MapEntry("wrench", AppIcons.wrench),
  MapEntry("car", AppIcons.car),
  MapEntry("creditCard", AppIcons.creditCard),
  MapEntry("globe", AppIcons.globe),
  MapEntry("receipt", AppIcons.receipt),
  MapEntry("house", AppIcons.house),
  MapEntry("buildingApartment", AppIcons.buildingApartment),
  MapEntry("lightning", AppIcons.lightning),
  MapEntry("firstAidKit", AppIcons.firstAidKit),
  MapEntry("pill", AppIcons.pill),
  MapEntry("heart", AppIcons.heart),
  MapEntry("repeat", AppIcons.repeat),
  MapEntry("fileText", AppIcons.fileText),
  MapEntry("bank", AppIcons.bank),
  MapEntry("wallet", AppIcons.wallet),
  MapEntry("gavel", AppIcons.gavel),
  MapEntry("umbrella", AppIcons.umbrella),
  MapEntry("suitcaseRolling", AppIcons.suitcaseRolling),
  MapEntry("tag", AppIcons.tag),
  MapEntry("star", AppIcons.star),
  MapEntry("calendarCheck", AppIcons.calendarCheck),
]);

/// Icon key of a built-in category.
String deadlineTypeIconKey(DeadlineType type) => switch (canonicalDeadlineKind(type)) {
  DeadlineType.carInsurance => "shieldCheck",
  DeadlineType.carInspection => "wrench",
  DeadlineType.idCard || DeadlineType.passport || DeadlineType.drivingLicence => "creditCard",
  DeadlineType.warranty => "receipt",
  DeadlineType.lease => "house",
  DeadlineType.internetPhone => "lightning",
  DeadlineType.medicalCheck => "firstAidKit",
  DeadlineType.subscription => "repeat",
  DeadlineType.invoice => "fileText",
  DeadlineType.other => "calendarCheck",
};

IconData deadlineIcon(String key) => deadlineCategoryIcons[key] ?? AppIcons.calendarCheck;

/// The category of [deadline] among [categories] (see `resolveDeadlineCategories`): its own category, else its
/// built-in one, else "Inne" (its category was removed). Null only while [categories] is empty.
DeadlineCategoryInfo? deadlineCategoryOf(Deadline deadline, Iterable<DeadlineCategoryInfo> categories) {
  final visible = categories.where((category) => !category.hidden);
  final kind = canonicalDeadlineKind(deadline.type);
  return visible.where((category) => category.id != null && category.id == deadline.categoryId).firstOrNull ??
      visible.where((category) => category.kind == kind).firstOrNull ??
      visible.where((category) => category.kind == DeadlineType.other).firstOrNull;
}

/// Name of the deadline's category, the built-in name while the categories load.
String deadlineCategoryName(Deadline deadline, Iterable<DeadlineCategoryInfo> categories) =>
    deadlineCategoryOf(deadline, categories)?.name ?? deadlineTypeName(deadline.type);

/// Icon of the deadline's category, the built-in icon while the categories load.
IconData deadlineCategoryIcon(Deadline deadline, Iterable<DeadlineCategoryInfo> categories) =>
    deadlineIcon(deadlineCategoryOf(deadline, categories)?.icon ?? deadlineTypeIconKey(deadline.type));

/// Name and icon of the category a type hint (a scanned document, an e-mail) would go to.
({String name, IconData icon}) deadlineKindLabel(DeadlineType type, Iterable<DeadlineCategoryInfo> categories) {
  final category = categories
      .where((category) => !category.hidden && category.kind == canonicalDeadlineKind(type))
      .firstOrNull;
  return (
    name: category?.name ?? deadlineTypeName(type),
    icon: deadlineIcon(category?.icon ?? deadlineTypeIconKey(type)),
  );
}

/// Days at or under which a deadline gets the warning badge (docs/design/design-system.md → progi).
const deadlineWarningDays = 7;
