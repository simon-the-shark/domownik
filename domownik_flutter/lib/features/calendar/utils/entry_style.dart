import "package:flutter/widgets.dart";

import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../models/person_tone.dart";
import "../../../theme/app_colors.dart";
import "../models/agenda_entry.dart";

/// The colours of an agenda entry: an event in its person's colour ("Dom" and all-day ones in mustard), a deadline in
/// mustard, a medicine date in sage, a task plain.
({Color background, Color foreground}) entryColors(AgendaEntry entry, HouseholdState? household, AppColors c) =>
    switch (entry) {
      AgendaEvent(:final event) => switch (switch (household?.memberById(event.memberId)) {
        final member? => household?.toneOf(member),
        null => null,
      }) {
        _ when event.allDay => (background: c.mustardSoft, foreground: c.onMustardSoft),
        PersonTone.a => (background: c.cobaltSoft, foreground: c.onCobaltSoft),
        PersonTone.c => (background: c.claySoft, foreground: c.onClaySoft),
        PersonTone.d => (background: c.sageSoft, foreground: c.onSageSoft),
        PersonTone.b || null => (background: c.mustardSoft, foreground: c.onMustardSoft),
      },
      AgendaDeadline() => (background: c.mustardSoft, foreground: c.onMustardSoft),
      AgendaMedicine() => (background: c.sageSoft, foreground: c.onSageSoft),
      AgendaTask() => (background: c.surfaceSunk, foreground: c.ink),
    };

/// The one-line name of an entry, as the month view shows it.
String entryTitle(AgendaEntry entry) => switch (entry) {
  AgendaEvent(:final event) => event.busyOnly ? t.calendar.event.busy : event.title,
  AgendaDeadline(:final deadline) => deadline.title,
  AgendaMedicine(:final medicine, :final prescription) =>
    prescription
        ? t.calendar.medicine.prescriptionEnds(name: medicine.name)
        : t.calendar.medicine.purchase(name: medicine.name),
  AgendaTask(:final task) => task.title,
};
