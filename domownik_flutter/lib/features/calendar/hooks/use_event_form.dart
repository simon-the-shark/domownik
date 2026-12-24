import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../hooks/use_form_group.dart";
import "../../../hooks/use_save.dart";
import "../../../models/household_state.dart";
import "../../../utils/dates.dart";
import "../../../utils/validate_form.dart";
import "../api/events_repository.dart";
import "../models/event_draft.dart";
import "../models/event_form.dart";
import "../utils/event_rows.dart";

/// The event form as it stands: the typed texts, what is picked, and saving both.
class EventEditing {
  const EventEditing._({
    required this.form,
    required this.draft,
    required this.onlyOneDay,
    required this.endBeforeStart,
    required this.save,
    required this._edit,
  });

  final EventFormForm form;
  final EventDraft draft;

  /// One day of a series is changed, not the whole one: whose it is and how it repeats stay.
  final bool onlyOneDay;

  /// The last try to save found the end before the start.
  final bool endBeforeStart;
  final VoidCallback save;
  final ValueChanged<EventDraft> _edit;

  void edit(EventDraft Function(EventDraft draft) change) => _edit(change(draft));
}

/// The state of the event form: a new event on [day], or [event]. [onSaved] runs once it is stored.
EventEditing useEventForm(
  WidgetRef ref, {
  required CalendarEvent? event,
  required DateTime day,
  required HouseholdState household,
  required VoidCallback onSaved,
}) {
  final form = EventFormForm(
    useFormGroup(() => EventFormForm.formElements(event == null ? const EventForm() : _textsOf(event))),
    null,
    null,
  );
  final draft = useState(
    useMemoized(() => event == null ? EventDraft.fresh(day: day, memberId: household.me?.id) : EventDraft.of(event)),
  );
  final endBeforeStart = useState(false);
  final EventDraft(:allDay, :wholeSeries) = draft.value;
  final occurrence = event != null && isOccurrence(event);
  final onlyOneDay = event?.recurringEventId != null || (occurrence && !wholeSeries);

  // The hours are hidden for whole days: a mistake left in them must not block saving.
  useEffect(() {
    for (final control in [form.startControl, form.endControl]) {
      allDay ? control.markAsDisabled() : control.markAsEnabled();
    }
    return null;
  }, [allDay]);

  final save = useSave(() async {
    final EventForm(:start, :end) = form.model;
    final (:times, :error) = eventTimes(
      day: draft.value.day,
      lastDay: draft.value.lastDay,
      allDay: allDay,
      start: parseTime(start),
      end: parseTime(end),
    );
    final missing = switch (error) {
      EventTimesError.startMissing => form.startControl,
      EventTimesError.endMissing => form.endControl,
      _ => null,
    };
    missing?.setErrors({ValidationMessage.required: true});
    endBeforeStart.value = error == EventTimesError.endBeforeStart;
    if (!validateForm(form.form) || times == null) return;

    final repository = ref.read(eventsRepositoryProvider.notifier);
    if (occurrence && onlyOneDay) {
      await repository.save(occurrenceRow(event, form: form.model, times: times, allDay: allDay));
    } else {
      final before = event == null ? null : seriesOf(ref, event);
      // A series deleted meanwhile on another device has nothing left to change.
      if (before != null || event == null) {
        await repository.save(
          eventRow(
            before,
            form: form.model,
            times: before != null && occurrence
                ? seriesTimes(before, occurrence: event, times: times, allDay: allDay)
                : times,
            allDay: allDay,
            memberId: draft.value.memberId,
            recurrence: draft.value.recurrence,
          ),
          before: before,
        );
      }
    }
    onSaved();
  });

  return EventEditing._(
    form: form,
    draft: draft.value,
    onlyOneDay: onlyOneDay,
    endBeforeStart: endBeforeStart.value,
    save: save,
    edit: (value) {
      if (value.lastDay != draft.value.lastDay) endBeforeStart.value = false;
      draft.value = value;
    },
  );
}

/// Whether [event] is one day of a series, as `expandEvents` unfolds it. A day changed before has a row of its own.
bool isOccurrence(CalendarEvent event) => event.recurrence != null && event.originalStartsAt != null;

/// The stored row [event] is a day of, null when the series is gone; any other event is its own row.
CalendarEvent? seriesOf(WidgetRef ref, CalendarEvent event) => isOccurrence(event)
    ? ref.read(eventsRepositoryProvider).value?.where((row) => row.id == event.id).firstOrNull
    : event;

EventForm _textsOf(CalendarEvent event) {
  final endsAt = event.endsAt;
  return EventForm(
    title: event.title,
    start: event.allDay ? "" : formatTime(event.startsAt),
    end: event.allDay || endsAt == null ? "" : formatTime(endsAt),
    place: event.place ?? "",
    notes: event.notes ?? "",
  );
}
