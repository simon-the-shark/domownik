import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../utils/trip_labels.dart";

/// The weather the list is worked out from, where it comes from, and refreshing it or setting it by hand.
class WeatherCard extends StatelessWidget {
  const WeatherCard({
    required this.trip,
    required this.days,
    required this.loading,
    required this.onRefresh,
    required this.onSetManually,
    required this.onOutdoorHours,
    super.key,
  });

  final Trip trip;
  final int days;
  final bool loading;

  /// Null without a destination (nothing to ask the forecast about).
  final VoidCallback? onRefresh;
  final VoidCallback onSetManually;

  /// From which hour to which one we are outside (the weather counts only those).
  final VoidCallback onOutdoorHours;

  @override
  Widget build(BuildContext context) {
    final t = context.t.trips.weather;
    final c = context.appColors;
    final summary = weatherLabel(trip);
    final source = weatherSourceLabel(trip, days);
    final icon = switch (trip) {
      Trip(snowDays: final snow?) when snow > 0 => AppIcons.snowflake,
      Trip(rainDays: final rain?) when rain > 0 => AppIcons.cloudRain,
      Trip(maxTemp: final max?) when max >= 20 => AppIcons.sun,
      Trip(minTemp: _?) => AppIcons.cloudSun,
      _ => AppIcons.thermometerSimple,
    };
    final onRefresh = this.onRefresh;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: AppSizes.icon, color: c.cobalt),
              const Gap(AppSpacing.sm),
              Expanded(
                child: Text(
                  summary ?? t.none,
                  style: summary == null ? context.typo.secondary : context.typo.bodyStrong,
                ),
              ),
            ],
          ),
          if (source != null) ...[const Gap(AppSpacing.xs), Text(source, style: context.typo.secondary)],
          if (trip.weatherSource != TripWeatherSource.manual) ...[
            const Gap(AppSpacing.xs),
            Text(outdoorLabel(trip), style: context.typo.secondary),
          ],
          const Gap(AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              if (onRefresh != null)
                AppButton(
                  label: t.refresh,
                  icon: AppIcons.arrowsClockwise,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.soft,
                  onPressed: loading ? null : onRefresh,
                ),
              // Weather set by hand is for the whole day.
              if (trip.weatherSource != TripWeatherSource.manual)
                AppButton(
                  label: context.t.trips.outdoor.change,
                  icon: AppIcons.clock,
                  size: AppButtonSize.small,
                  variant: AppButtonVariant.text,
                  onPressed: onOutdoorHours,
                ),
              AppButton(
                label: t.setManually,
                size: AppButtonSize.small,
                variant: AppButtonVariant.text,
                onPressed: onSetManually,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
