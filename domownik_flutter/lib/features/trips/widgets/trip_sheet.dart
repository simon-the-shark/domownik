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
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../api/trips_repository.dart";
import "../models/trip_form.dart";
import "../models/trip_view.dart";
import "day_chip_field.dart";

/// Add a trip by hand or change one: name, destination (for the weather) and days. A trip planned from a calendar
/// event takes its days from the event.
class TripSheet extends HookConsumerWidget {
  const TripSheet({required this.view, required this.onSaved, this.onDelete, super.key});

  /// Null for a new trip.
  final TripView? view;
  final ValueChanged<Trip> onSaved;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.trips.sheet;
    final view = this.view;
    final trip = view?.trip;
    final form = TripFormForm(
      useFormGroup(
        () => TripFormForm.formElements(TripForm(title: trip?.title ?? "", destination: trip?.destination ?? "")),
      ),
      null,
      null,
    );
    final start = useState(view?.start ?? addDays(today(), 1));
    final end = useState(view?.end ?? addDays(today(), 3));
    final linked = view?.event != null;
    final endError = useState<String?>(null);
    final onDelete = this.onDelete;

    Future<void> save() async {
      if (!form.form.valid) {
        form.form.markAllAsTouched();
        return;
      }
      if (end.value.isBefore(start.value)) {
        endError.value = t.endBeforeStart;
        return;
      }
      final model = form.model;
      final destination = model.destination.trim();
      final placeChanged = destination != (trip?.destination ?? "");
      final row =
          (trip ??
                  Trip(
                    title: "",
                    startsOn: storeDay(start.value),
                    endsOn: storeDay(end.value),
                    createdAt: clock.now().toUtc(),
                  ))
              .copyWith(
                title: model.title.trim(),
                destination: destination.isEmpty ? null : destination,
                startsOn: linked ? trip!.startsOn : storeDay(start.value),
                endsOn: linked ? trip!.endsOn : storeDay(end.value),
              );
      // A new place needs new weather (unless it was set by hand).
      if (placeChanged && row.weatherSource != TripWeatherSource.manual) row.weatherUpdatedAt = null;
      final saved = await ref.read(tripsRepositoryProvider.notifier).save(row, before: trip);
      if (!context.mounted) return;
      Navigator.of(context).pop();
      onSaved(saved);
    }

    return AppSheetBody(
      footer: AppButton(expand: true, label: context.t.common.save, onPressed: () => unawaited(save())),
      child: ReactiveForm(
        formGroup: form.form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            ReactiveAppTextField<String>(formControl: form.titleControl, label: t.titleLabel, hint: t.titleHint),
            const Gap(AppSpacing.md),
            ReactiveAppTextField<String>(
              formControl: form.destinationControl,
              label: t.destinationLabel,
              hint: t.destinationHint,
            ),
            const Gap(AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: DayChipField(
                    label: t.start,
                    day: start.value,
                    onChanged: linked
                        ? null
                        : (day) {
                            start.value = day;
                            if (end.value.isBefore(day)) end.value = day;
                          },
                  ),
                ),
                Expanded(
                  child: DayChipField(
                    label: t.end,
                    day: end.value,
                    onChanged: linked
                        ? null
                        : (day) {
                            end.value = day;
                            endError.value = null;
                          },
                  ),
                ),
              ],
            ),
            if (linked) ...[const Gap(AppSpacing.xs), Text(t.fromCalendar, style: context.typo.secondary)],
            if (endError.value case final error?) ...[
              const Gap(AppSpacing.xs),
              Text(error, style: context.typo.secondary.copyWith(color: context.appColors.danger)),
            ],
            if (onDelete != null) ...[
              const Gap(AppSpacing.sm),
              AppButton(
                label: t.delete,
                variant: AppButtonVariant.text,
                onPressed: () {
                  Navigator.of(context).pop();
                  onDelete();
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
