import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/recurrence.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/date_chip_field.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../hooks/use_event_form.dart";
import "../models/event_form.dart";

/// When the event is: its days, whole days or hours, and how it repeats.
class EventTimeFields extends StatelessWidget {
  const EventTimeFields({required this.editing, super.key});

  final EventEditing editing;

  @override
  Widget build(BuildContext context) {
    final t = context.t.calendar.event;
    final EventEditing(:draft, :edit) = editing;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Pair(
          DateChipField(
            relative: true,
            label: t.dayLabel,
            day: draft.day,
            onChanged: (day) => edit((draft) => draft.movedTo(day)),
          ),
          DateChipField(
            relative: true,
            label: t.endDayLabel,
            day: draft.lastDay,
            onChanged: (day) => edit((draft) => draft.copyWith(lastDay: day)),
          ),
        ),
        if (draft.allDay && editing.endBeforeStart) const _EndError(),
        const Gap(AppSpacing.md),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppChip(
            label: t.allDayLabel,
            icon: AppIcons.sun,
            selected: draft.allDay,
            onTap: () => edit((draft) => draft.copyWith(allDay: !draft.allDay)),
          ),
        ),
        if (!editing.onlyOneDay) ...[const Gap(AppSpacing.md), _RepeatChips(editing: editing)],
        if (!draft.allDay) ...[
          const Gap(AppSpacing.md),
          _Pair(
            _HourField(control: editing.form.startControl, label: t.startLabel, hint: "18:00"),
            _HourField(control: editing.form.endControl, label: t.endLabel, hint: "19:30"),
          ),
          if (editing.endBeforeStart) const _EndError(),
        ],
      ],
    );
  }
}

/// Two fields side by side.
class _Pair extends StatelessWidget {
  const _Pair(this.first, this.second);

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: first),
      const Gap(AppSpacing.md),
      Expanded(child: second),
    ],
  );
}

class _HourField extends StatelessWidget {
  const _HourField({required this.control, required this.label, required this.hint});

  final FormControl<String> control;
  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) => ReactiveAppTextField<String>(
    formControl: control,
    label: label,
    hint: hint,
    keyboardType: TextInputType.datetime,
    validationMessages: {
      for (final key in [TimeValidator.key, ValidationMessage.required]) key: (_) => context.t.common.validation.time,
    },
  );
}

class _EndError extends StatelessWidget {
  const _EndError();

  @override
  Widget build(BuildContext context) => Text(
    context.t.calendar.event.endBeforeStart,
    style: context.typo.caption.copyWith(color: context.appColors.danger),
  );
}

class _RepeatChips extends StatelessWidget {
  const _RepeatChips({required this.editing});

  final EventEditing editing;

  @override
  Widget build(BuildContext context) {
    final t = context.t.calendar.event;
    final EventEditing(:draft, :edit) = editing;
    AppChip chip(RepeatFrequency? repeat, String label, {required bool selected}) =>
        AppChip(label: label, selected: selected, onTap: () => edit((draft) => draft.repeated(repeat)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(t.repeatLabel, style: context.typo.secondary),
        const Gap(AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            // Nothing is picked for a rule from Google the chips can't say (every two weeks).
            chip(null, t.repeat.none, selected: draft.recurrence == null),
            for (final (repeat, label) in [
              (RepeatFrequency.daily, t.repeat.daily),
              (RepeatFrequency.weekly, t.repeat.weekly),
              (RepeatFrequency.monthly, t.repeat.monthly),
              (RepeatFrequency.yearly, t.repeat.yearly),
            ])
              chip(repeat, label, selected: draft.repeat == repeat),
          ],
        ),
      ],
    );
  }
}
