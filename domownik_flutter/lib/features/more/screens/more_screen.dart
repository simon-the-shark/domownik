import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart" show ThemeMode;

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/settings_provider.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_segmented_control.dart";

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.more;
    final themeMode = ref.watch(settingsProvider.select((settings) => settings.themeMode));
    return AppScreen(
      title: t.title,
      slivers: [
        SliverToBoxAdapter(
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.appearance, style: context.typo.section),
                const Gap(AppSpacing.md),
                AppSegmentedControl(
                  segments: [
                    (ThemeMode.system, t.themeSystem),
                    (ThemeMode.light, t.themeLight),
                    (ThemeMode.dark, t.themeDark),
                  ],
                  selected: themeMode,
                  onChanged: ref.read(settingsProvider.notifier).setThemeMode,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
