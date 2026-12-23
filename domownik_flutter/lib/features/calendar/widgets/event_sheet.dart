import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/trip_detection.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/member_picker.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../api/events_repository.dart";
import "../hooks/use_event_form.dart";
import "event_time_fields.dart";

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
  final HouseholdState household;

  /// The event was deleted, a series together with its changed days.
  final void Function(CalendarEvent deleted, List<CalendarEvent> days) onDeleted;

  /// One day of a series was left out: the row that says so and the day as it was.
  final void Function(CalendarEvent skipped, CalendarEvent occurrence) onSkipped;

  /// Plans a trip for the event (by id); offered when the event looks like one.
  final ValueChanged<String> onPlanTrip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.calendar.event;
    final event = this.event;
    void close() {
      if (context.mounted) Navigator.of(context).pop();
    }

    final editing = useEventForm(ref, event: event, day: day, household: household, onSaved: close);
    final repository = ref.watch(eventsRepositoryProvider.notifier);
    final EventEditing(:form, :draft, :onlyOneDay) = editing;

    void remove(CalendarEvent event) {
      close();
      if (onlyOneDay) {
        unawaited(repository.skipOccurrence(event).then((skipped) => onSkipped(skipped, event)));
      } else if (seriesOf(ref, event) case final row?) {
        unawaited(repository.delete(row).then((days) => onDeleted(row, days)));
      }
    }

    return AppSheetBody(
      footer: AppButton(label: context.t.common.save, expand: true, onPressed: editing.save),
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (event != null) ...[
              _ConflictNote(event: event),
              _PlanTrip(
                event: event,
                onPlan: (id) {
                  close();
                  onPlanTrip(id);
                },
              ),
              if (isOccurrence(event)) _SeriesScope(editing: editing),
            ],
            ReactiveAppTextField<String>(formControl: form.titleControl, label: t.titleLabel, hint: t.titleHint),
            const Gap(AppSpacing.md),
            EventTimeFields(editing: editing),
            if (!onlyOneDay) ...[
              const Gap(AppSpacing.md),
              Text(t.whoLabel, style: context.typo.secondary),
              const Gap(AppSpacing.xs),
              MemberPicker(
                household: household,
                selected: draft.memberId,
                onSelected: (member) => editing.edit((draft) => draft.copyWith(memberId: member)),
                shared: (label: context.t.calendar.home, icon: AppIcons.house),
              ),
            ],
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(formControl: form.placeControl, label: t.placeLabel),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(formControl: form.notesControl, label: t.notesLabel, maxLines: 4, minLines: 2),
            if (event != null) ...[
              const Gap(AppSpacing.sm),
              AppButton(
                label: onlyOneDay ? t.skipOccurrence : context.t.common.delete,
                icon: AppIcons.trash,
                variant: AppButtonVariant.text,
                expand: true,
                onPressed: () => remove(event),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// What Google's change of the event overwrote, until the person has seen it.
class _ConflictNote extends HookConsumerWidget {
  const _ConflictNote({required this.event});

  final CalendarEvent event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seen = useState(false);
    final note = event.conflictNote;
    if (note == null || seen.value) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(note, style: context.typo.secondary.copyWith(color: context.appColors.danger)),
        AppButton(
          label: context.t.calendar.event.conflictOk,
          size: AppButtonSize.small,
          variant: AppButtonVariant.text,
          onPressed: () {
            seen.value = true;
            unawaited(ref.read(eventsRepositoryProvider.notifier).dismissConflict(event));
          },
        ),
        const Gap(AppSpacing.sm),
      ],
    );
  }
}

/// Offers the packing list, for a saved event that looks like a trip.
class _PlanTrip extends StatelessWidget {
  const _PlanTrip({required this.event, required this.onPlan});

  final CalendarEvent event;
  final ValueChanged<String> onPlan;

  @override
  Widget build(BuildContext context) {
    final id = event.id;
    if (id == null || !looksLikeTrip(event)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppButton(
        label: context.t.calendar.event.planTrip,
        icon: AppIcons.suitcaseRolling,
        variant: AppButtonVariant.soft,
        onPressed: () => onPlan(id.toString()),
      ),
    );
  }
}

/// Whether the change is for this day only or for the whole series.
class _SeriesScope extends StatelessWidget {
  const _SeriesScope({required this.editing});

  final EventEditing editing;

  @override
  Widget build(BuildContext context) {
    final t = context.t.calendar.event;
    final wholeSeries = editing.draft.wholeSeries;
    void pick({required bool wholeSeries}) => editing.edit((draft) => draft.copyWith(wholeSeries: wholeSeries));
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Wrap(
        spacing: AppSpacing.xs,
        children: [
          AppChip(label: t.scopeOne, selected: !wholeSeries, onTap: () => pick(wholeSeries: false)),
          AppChip(label: t.scopeSeries, selected: wholeSeries, onTap: () => pick(wholeSeries: true)),
        ],
      ),
    );
  }
}
