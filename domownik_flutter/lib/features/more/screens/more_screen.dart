import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart" show ThemeMode;

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/auth_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/settings_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_segmented_control.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/pressable.dart";
import "../widgets/household_card.dart";

class MoreScreen extends ConsumerWidget {
  const MoreScreen({
    required this.onOpenRecipes,
    required this.onOpenMedicine,
    required this.onOpenDeadlines,
    required this.onOpenCharges,
    required this.onOpenReport,
    super.key,
  });

  final VoidCallback onOpenRecipes;
  final VoidCallback onOpenMedicine;
  final VoidCallback onOpenDeadlines;
  final VoidCallback onOpenCharges;
  final VoidCallback onOpenReport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.more;
    final themeMode = ref.watch(settingsProvider.select((settings) => settings.themeMode));
    return AppScreen(
      title: t.title,
      slivers: [
        SliverToBoxAdapter(
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
            child: Column(
              children: [
                _ModuleLink(icon: AppIcons.cookingPot, label: t.modules.recipes, onTap: onOpenRecipes),
                _ModuleLink(icon: AppIcons.firstAidKit, label: t.modules.medicine, onTap: onOpenMedicine),
                _ModuleLink(icon: AppIcons.shieldCheck, label: t.modules.deadlines, onTap: onOpenDeadlines),
                _ModuleLink(icon: AppIcons.repeat, label: t.modules.charges, onTap: onOpenCharges),
                _ModuleLink(icon: AppIcons.chartBar, label: t.modules.report, onTap: onOpenReport),
              ],
            ),
          ),
        ),
        const SliverGap(AppSpacing.md),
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

class _ModuleLink extends StatelessWidget {
  const _ModuleLink({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Pressable(
      onTap: onTap,
      shape: AppShapes.rounded(AppRadius.sm),
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.row),
        child: Row(
          children: [
            Icon(icon, size: AppSizes.icon, color: c.inkMuted),
            const Gap(AppSpacing.md),
            Expanded(child: Text(label, style: context.typo.body)),
            Icon(AppIcons.caretRight, size: AppSizes.iconSmall, color: c.inkMuted),
          ],
        ),
      ),
    );
  }
}
