import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../config/trips_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_chip.dart";

/// The weather picked by hand: how warm, and whether rain or snow is coming.
class ManualWeatherSheet extends HookWidget {
  const ManualWeatherSheet({required this.onSave, super.key});

  final void Function(ManualWeather weather, {required bool rain, required bool snow}) onSave;

  @override
  Widget build(BuildContext context) {
    final t = context.t.trips.weather;
    final weather = useState(ManualWeather.warm);
    final rain = useState(false);
    final snow = useState(false);
    String label(ManualWeather value) => switch (value) {
      ManualWeather.hot => t.kinds.hot,
      ManualWeather.warm => t.kinds.warm,
      ManualWeather.cool => t.kinds.cool,
      ManualWeather.cold => t.kinds.cold,
      ManualWeather.frost => t.kinds.frost,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final value in ManualWeather.values)
              AppChip(label: label(value), selected: weather.value == value, onTap: () => weather.value = value),
          ],
        ),
        const Gap(AppSpacing.md),
        Wrap(
          spacing: AppSpacing.xs,
          children: [
            AppChip(
              label: t.rainy,
              icon: AppIcons.cloudRain,
              selected: rain.value,
              onTap: () => rain.value = !rain.value,
            ),
            AppChip(
              label: t.snowy,
              icon: AppIcons.snowflake,
              selected: snow.value,
              onTap: () => snow.value = !snow.value,
            ),
          ],
        ),
        const Gap(AppSpacing.lg),
        AppButton(
          label: t.save,
          onPressed: () {
            Navigator.of(context).pop();
            onSave(weather.value, rain: rain.value, snow: snow.value);
          },
        ),
      ],
    );
  }
}
