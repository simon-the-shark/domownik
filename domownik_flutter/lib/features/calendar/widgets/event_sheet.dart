import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_save.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/blank_to_null.dart";
import "../../../utils/dates.dart";
import "../../../utils/google_event_mapping.dart";
import "../../../utils/recurrence.dart";
import "../../../utils/trip_detection.dart";
import "../../../utils/validate_form.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../api/events_repository.dart";
import "../models/event_form.dart";
import "date_field.dart";

/// Add or edit an event. "Whose": mine, another person's or the shared "Dom" calendar. An occurrence of a series (as
/// unfolded by `expandEvents`) is changed either alone, as an exception of the series, or as the whole series.
class EventSheet extends HookConsumerWidget {
  const EventSheet({
    required this.event,
    required this.day,
    required this.household,
    required this.onDeleted,
    required this.onSkipped,
    required this.onPlanTrip,
    super.key,
  });

  /// Null for a new event on [day].
  final CalendarEvent? event;
  final DateTime day;
  final HouseholdState? household;
  final ValueChanged<CalendarEvent> onDeleted;

  /// One day of a series was left out: the row that says so and the day as it was.
  final void Function(CalendarEvent skipped, CalendarEvent occurrence) onSkipped;

  /// Plans a trip for the event (by id); offered when the event looks like one.
  final ValueChanged<String> onPlanTrip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.calendar.event;
    final event = this.event;
    final endsAt = event?.endsAt;
    final form = EventFormForm(
      useFormGroup(
        () => EventFormForm.formElements(
          event == null
              ? const EventForm()
              : EventForm(
                  title: event.title,
                  start: event.allDay ? "" : formatTime(event.startsAt),
                  end: event.allDay || endsAt == null ? "" : formatTime(endsAt),
                  place: event.place ?? "",
                  notes: event.notes ?? "",
                ),
        ),
      ),
      null,
      null,
    );
    final selectedDay = useState(
      event == null ? day : (event.allDay ? readDay(event.startsAt) : dateOnly(event.startsAt)),
    );
    // Inclusive: the day a multi-day event ends on (the start day for a one-day event).
    final endDay = useState(switch ((event, endsAt)) {
      (null, _) => day,
      (final event?, null) => event.allDay ? readDay(event.startsAt) : dateOnly(event.startsAt),
      (final event?, final end?) => event.allDay ? readDay(end) : dateOnly(end),
    });
    final allDay = useState(event?.allDay ?? false);
    final whose = useState<UuidValue?>(event == null ? household?.me?.id : event.memberId);
    final endError = useState<String?>(null);
    final repository = ref.watch(eventsRepositoryProvider.notifier);
    final occurrence = event != null && event.recurrence != null && event.originalStartsAt != null;
    final wholeSeries = useState(false);
    final repeat = useState(frequencyOf(event?.recurrence));
    final repeatTouched = useState(false);
    final conflict = useState(event?.conflictNote);
    final timeMessages = {TimeValidator.key: (_) => context.t.common.validation.time};

    final save = useSave(() async {
      final model = form.model;
      final start = parseTime(model.start);
      final end = parseTime(model.end);
      if (!allDay.value && start == null) {
        form.startControl.setErrors({ValidationMessage.required: true});
      }
      if (!validateForm(form.form)) return;
      final day = selectedDay.value;
      final lastDay = endDay.value;
      if (lastDay.isBefore(day)) {
        endError.value = t.endBeforeStart;
        return;
      }
      final multiDay = lastDay.isAfter(day);
      DateTime at(DateTime on, ({int hour, int minute}) time) =>
          DateTime(on.year, on.month, on.day, time.hour, time.minute);
      final startsAt = allDay.value ? storeDay(day) : at(day, start!).toUtc();
      if (!allDay.value && multiDay && end == null) {
        form.endControl.setErrors({ValidationMessage.required: true});
        form.form.markAllAsTouched();
        return;
      }
      final endTime = allDay.value
          ? (multiDay ? storeDay(lastDay) : null)
          : (end == null ? null : at(lastDay, end).toUtc());
      if (!allDay.value && endTime != null && !endTime.isAfter(startsAt)) {
        endError.value = t.endBeforeStart;
        return;
      }
      endError.value = null;
      final recurrence = repeatTouched.value
          ? (repeat.value == null ? null : recurrenceOf(repeat.value!))
          : event?.recurrence;
      if (occurrence && !wholeSeries.value) {
        // One day of a series: an exception row in the series' calendar.
        await repository.save(
          CalendarEvent(
            title: model.title.trim(),
            startsAt: startsAt,
            endsAt: endTime,
            allDay: allDay.value,
            place: model.place.blankToNull,
            notes: model.notes.blankToNull,
            memberId: event.memberId,
            googleCalendarId: event.googleCalendarId,
            recurringEventId: event.googleEventId ?? googleIdOf(event.id!),
            originalStartsAt: event.originalStartsAt,
            createdAt: clock.now().toUtc(),
          ),
        );
        if (context.mounted) Navigator.of(context).pop();
        return;
      }
      var base = event ?? CalendarEvent(title: "", startsAt: startsAt, allDay: false, createdAt: clock.now().toUtc());
      var rowStart = startsAt;
      var rowEnd = endTime;
      if (occurrence) {
        // The whole series: the same change of day and time, from the series' own first day.
        final series = ref.read(eventsRepositoryProvider).value?.where((row) => row.id == event.id).firstOrNull;
        if (series == null) return;
        base = series;
        final shift = startsAt.difference(event.startsAt);
        rowStart = series.startsAt.add(shift);
        rowEnd = endTime?.add(series.startsAt.difference(event.startsAt));
      }
      final row = base.copyWith(
        title: model.title.trim(),
        startsAt: rowStart,
        endsAt: rowEnd,
        allDay: allDay.value,
        place: model.place.blankToNull,
        notes: model.notes.blankToNull,
        memberId: whose.value,
        recurrence: recurrence,
        originalStartsAt: null,
      );
      await repository.save(row, before: base);
      if (context.mounted) Navigator.of(context).pop();
    });

    final me = household?.me;
    final eventId = event?.id;
    return AppSheetBody(
      footer: AppButton(label: context.t.common.save, expand: true, onPressed: save),
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (conflict.value case final note?) ...[
              Text(note, style: context.typo.secondary.copyWith(color: context.appColors.danger)),
              AppButton(
                label: t.conflictOk,
                size: AppButtonSize.small,
                variant: AppButtonVariant.text,
                onPressed: () {
                  conflict.value = null;
                  if (event != null) unawaited(repository.dismissConflict(event));
                },
              ),
              const Gap(AppSpacing.sm),
            ],
            if (eventId != null && looksLikeTrip(event!)) ...[
              AppButton(
                label: t.planTrip,
                icon: AppIcons.suitcaseRolling,
                variant: AppButtonVariant.soft,
                onPressed: () {
                  Navigator.of(context).pop();
                  onPlanTrip(eventId.toString());
                },
              ),
              const Gap(AppSpacing.md),
            ],
            if (occurrence) ...[
              Wrap(
                spacing: AppSpacing.xs,
                children: [
                  AppChip(label: t.scopeOne, selected: !wholeSeries.value, onTap: () => wholeSeries.value = false),
                  AppChip(label: t.scopeSeries, selected: wholeSeries.value, onTap: () => wholeSeries.value = true),
                ],
              ),
              const Gap(AppSpacing.md),
            ],
            ReactiveAppTextField<String>(formControl: form.titleControl, label: t.titleLabel, hint: t.titleHint),
            const Gap(AppSpacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DateField(
                    label: t.dayLabel,
                    day: selectedDay.value,
                    onChanged: (value) {
                      // The end moves along, so the event keeps its length.
                      endDay.value = addDays(
                        endDay.value,
                        storeDay(value).difference(storeDay(selectedDay.value)).inDays,
                      );
                      selectedDay.value = value;
                    },
                  ),
                ),
                const Gap(AppSpacing.md),
                Expanded(
                  child: DateField(
                    label: t.endDayLabel,
                    day: endDay.value,
                    onChanged: (value) {
                      endDay.value = value;
                      endError.value = null;
                    },
                  ),
                ),
              ],
            ),
            if (allDay.value && endError.value != null)
              Text(endError.value!, style: context.typo.caption.copyWith(color: context.appColors.danger)),
            const Gap(AppSpacing.md),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                AppChip(
                  label: t.allDayLabel,
                  icon: AppIcons.sun,
                  selected: allDay.value,
                  onTap: () => allDay.value = !allDay.value,
                ),
              ],
            ),
            if (!occurrence || wholeSeries.value) ...[
              const Gap(AppSpacing.md),
              Text(t.repeatLabel, style: context.typo.secondary),
              const Gap(AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  for (final (value, label) in [
                    (null, t.repeat.none),
                    (RepeatFrequency.daily, t.repeat.daily),
                    (RepeatFrequency.weekly, t.repeat.weekly),
                    (RepeatFrequency.monthly, t.repeat.monthly),
                    (RepeatFrequency.yearly, t.repeat.yearly),
                  ])
                    AppChip(
                      label: label,
                      selected:
                          repeat.value == value && (repeatTouched.value || frequencyOf(event?.recurrence) == value),
                      onTap: () {
                        repeat.value = value;
                        repeatTouched.value = true;
                      },
                    ),
                ],
              ),
            ],
            if (!allDay.value) ...[
              const Gap(AppSpacing.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ReactiveAppTextField<String>(
                      formControl: form.startControl,
                      label: t.startLabel,
                      hint: "18:00",
                      keyboardType: TextInputType.datetime,
                      validationMessages: {
                        ...timeMessages,
                        ValidationMessage.required: (_) => context.t.common.validation.time,
                      },
                    ),
                  ),
                  const Gap(AppSpacing.md),
                  Expanded(
                    child: ReactiveAppTextField<String>(
                      formControl: form.endControl,
                      label: t.endLabel,
                      hint: "19:30",
                      keyboardType: TextInputType.datetime,
                      validationMessages: {
                        ...timeMessages,
                        ValidationMessage.required: (_) => context.t.common.validation.time,
                      },
                    ),
                  ),
                ],
              ),
              if (endError.value case final error?)
                Text(error, style: context.typo.caption.copyWith(color: context.appColors.danger)),
            ],
            if (!occurrence || wholeSeries.value) ...[
              const Gap(AppSpacing.md),
              Text(t.whoLabel, style: context.typo.secondary),
              const Gap(AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xs,
                children: [
                  if (me != null)
                    AppChip(label: me.name, selected: whose.value == me.id, onTap: () => whose.value = me.id),
                  for (final other in household?.others ?? const IListConst<Member>([]))
                    AppChip(label: other.name, selected: whose.value == other.id, onTap: () => whose.value = other.id),
                  AppChip(
                    label: context.t.calendar.home,
                    icon: AppIcons.house,
                    selected: whose.value == null,
                    onTap: () => whose.value = null,
                  ),
                ],
              ),
            ],
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(formControl: form.placeControl, label: t.placeLabel),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(formControl: form.notesControl, label: t.notesLabel, maxLines: 4, minLines: 2),
            if (event != null) ...[
              const Gap(AppSpacing.sm),
              AppButton(
                label: occurrence && !wholeSeries.value ? t.skipOccurrence : context.t.common.delete,
                icon: AppIcons.trash,
                variant: AppButtonVariant.text,
                expand: true,
                onPressed: () {
                  Navigator.of(context).pop();
                  if (occurrence && !wholeSeries.value) {
                    unawaited(repository.skipOccurrence(event).then((skipped) => onSkipped(skipped, event)));
                    return;
                  }
                  final row = occurrence
                      ? ref.read(eventsRepositoryProvider).value?.where((row) => row.id == event.id).firstOrNull
                      : event;
                  if (row != null) unawaited(repository.delete(row).then((_) => onDeleted(row)));
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
