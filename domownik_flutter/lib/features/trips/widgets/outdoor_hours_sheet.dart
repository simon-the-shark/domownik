import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../config/trips_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_icon_button.dart";
import "../utils/trip_labels.dart";

/// From which hour to which one we are outside each day; the weather then leaves the rest (nights indoors) out.
class OutdoorHoursSheet extends HookWidget {
  const OutdoorHoursSheet({required this.from, required this.to, required this.onSave, super.key});

  /// The hours set now; null for the whole day.
  final int? from;
  final int? to;

  /// Null for the whole day.
  final void Function(({int from, int to})? hours) onSave;

  @override
  Widget build(BuildContext context) {
    final t = context.t.trips.outdoor;
    final start = useState(from ?? TripsConfig.defaultOutdoorHours.from);
    final end = useState(to ?? TripsConfig.defaultOutdoorHours.to);
    void save(({int from, int to})? hours) {
      Navigator.of(context).pop();
      onSave(hours);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(t.hint, style: context.typo.secondary),
        const Gap(AppSpacing.md),
        _HourStepper(label: t.from, hour: start),
        const Gap(AppSpacing.sm),
        _HourStepper(label: t.to, hour: end),
        const Gap(AppSpacing.lg),
        AppButton(
          label: context.t.common.save,
          onPressed: start.value == end.value ? null : () => save((from: start.value, to: end.value)),
        ),
        AppButton(label: t.wholeDay, variant: AppButtonVariant.text, onPressed: () => save(null)),
      ],
    );
  }
}

/// "Od 8:00" with − and + that go round the clock.
class _HourStepper extends StatelessWidget {
  const _HourStepper({required this.label, required this.hour});

  final String label;
  final ValueNotifier<int> hour;

  @override
  Widget build(BuildContext context) {
    final t = context.t.trips.outdoor;
    return Row(
      children: [
        Expanded(child: Text(label, style: context.typo.body)),
        AppIconButton(
          icon: AppIcons.minus,
          tooltip: t.earlier,
          onPressed: () => hour.value = (hour.value + TripsConfig.hoursPerDay - 1) % TripsConfig.hoursPerDay,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: AppSizes.tap),
          child: Text(hourLabel(hour.value), style: context.typo.bodyStrong, textAlign: TextAlign.center),
        ),
        AppIconButton(
          icon: AppIcons.plus,
          tooltip: t.later,
          onPressed: () => hour.value = (hour.value + 1) % TripsConfig.hoursPerDay,
        ),
      ],
    );
  }
}
