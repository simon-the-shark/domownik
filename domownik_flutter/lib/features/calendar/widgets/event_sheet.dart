import "dart:async";

import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_form_group.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../api/events_repository.dart";
import "../models/event_form.dart";
import "date_field.dart";

/// Add or edit an event. "Whose": mine, the partner's or the shared "Dom" calendar.
class EventSheet extends HookConsumerWidget {
  const EventSheet({
    required this.event,
    required this.day,
    required this.household,
    required this.onDeleted,
    super.key,
  });

  /// Null for a new event on [day].
  final CalendarEvent? event;
  final DateTime day;
  final HouseholdState? household;
  final ValueChanged<CalendarEvent> onDeleted;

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
    final allDay = useState(event?.allDay ?? false);
    final whose = useState<UuidValue?>(event == null ? household?.me?.id : event.memberId);
    final endError = useState<String?>(null);
    final repository = ref.read(eventsRepositoryProvider.notifier);
    final timeMessages = {TimeValidator.key: (_) => context.t.common.validation.time};

    void save() {
      final model = form.model;
      final start = parseTime(model.start);
      final end = parseTime(model.end);
      if (!allDay.value && start == null) {
        form.startControl.setErrors({ValidationMessage.required: true});
      }
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      final day = selectedDay.value;
      DateTime at(({int hour, int minute}) time) => DateTime(day.year, day.month, day.day, time.hour, time.minute);
      final startsAt = allDay.value ? storeDay(day) : at(start!).toUtc();
      final endTime = allDay.value || end == null ? null : at(end).toUtc();
      if (endTime != null && !endTime.isAfter(startsAt)) {
        endError.value = t.endBeforeStart;
        return;
      }
      String? optional(String value) => value.trim().isEmpty ? null : value.trim();
      final row = (event ?? CalendarEvent(title: "", startsAt: startsAt, allDay: false, createdAt: clock.now().toUtc()))
          .copyWith(
            title: model.title.trim(),
            startsAt: startsAt,
            endsAt: endTime,
            allDay: allDay.value,
            place: optional(model.place),
            notes: optional(model.notes),
            memberId: whose.value,
          );
      unawaited(repository.save(row));
      Navigator.of(context).pop();
    }

    final me = household?.me;
    final partner = household?.partner;
    return SingleChildScrollView(
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ReactiveAppTextField<String>(formControl: form.titleControl, label: t.titleLabel, hint: t.titleHint),
            const Gap(AppSpacing.md),
            DateField(label: t.dayLabel, day: selectedDay.value, onChanged: (value) => selectedDay.value = value),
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
                      validationMessages: timeMessages,
                    ),
                  ),
                ],
              ),
              if (endError.value case final error?)
                Text(error, style: context.typo.caption.copyWith(color: context.appColors.danger)),
            ],
            const Gap(AppSpacing.md),
            Text(t.whoLabel, style: context.typo.secondary),
            const Gap(AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: [
                if (me != null)
                  AppChip(label: me.name, selected: whose.value == me.id, onTap: () => whose.value = me.id),
                if (partner != null)
                  AppChip(
                    label: partner.name,
                    selected: whose.value == partner.id,
                    onTap: () => whose.value = partner.id,
                  ),
                AppChip(
                  label: context.t.calendar.home,
                  icon: AppIcons.house,
                  selected: whose.value == null,
                  onTap: () => whose.value = null,
                ),
              ],
            ),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(formControl: form.placeControl, label: t.placeLabel),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(formControl: form.notesControl, label: t.notesLabel, maxLines: 4, minLines: 2),
            const Gap(AppSpacing.lg),
            AppButton(label: context.t.common.save, expand: true, onPressed: save),
            if (event != null) ...[
              const Gap(AppSpacing.sm),
              AppButton(
                label: context.t.common.delete,
                icon: AppIcons.trash,
                variant: AppButtonVariant.text,
                expand: true,
                onPressed: () {
                  Navigator.of(context).pop();
                  unawaited(repository.delete(event).then((_) => onDeleted(event)));
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
