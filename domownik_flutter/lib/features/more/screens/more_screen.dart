import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart" show ThemeMode;

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/auth_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/settings_provider.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_segmented_control.dart";
import "../widgets/household_card.dart";

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.more;
    final themeMode = ref.watch(settingsProvider.select((settings) => settings.themeMode));
    return AppScreen(
      title: t.title,
      slivers: [
        if (ref.watch(householdStateProvider).value case final state?) ...[
          SliverToBoxAdapter(child: HouseholdCard(state: state)),
          const SliverGap(AppSpacing.md),
        ],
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
        const SliverGap(AppSpacing.md),
        SliverToBoxAdapter(
          child: AppButton(
            label: t.signOut,
            variant: AppButtonVariant.outlined,
            onPressed: () => ref.read(authProvider.notifier).signOut(),
          ),
        ),
      ],
    );
  }
}
