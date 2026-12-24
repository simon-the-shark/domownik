import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart" show ThemeMode;

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/account_provider.dart";
import "../../../providers/auth_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../providers/settings_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_segmented_control.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/card_header.dart";
import "../../../widgets/delete_account_button.dart";
import "../../../widgets/masonry_columns.dart";
import "../../../widgets/reading_width.dart";
import "../widgets/about_card.dart";
import "../widgets/about_sheet.dart";
import "../widgets/assistant_card.dart";
import "../widgets/export_card.dart";
import "../widgets/household_card.dart";

/// Ustawienia: how the app looks and speaks on this phone, the household, the connected services, board mode, the
/// data export, the app's version (with its licenses and hidden logs), signing out and deleting the account.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({
    required this.onBack,
    required this.onOpenRatios,
    required this.onOpenBoard,
    required this.onOpenLicenses,
    required this.onOpenLogs,
    this.connections = const [],
    super.key,
  });

  final VoidCallback onBack;
  final VoidCallback onOpenRatios;

  /// The Today screen as a full-screen board for a tablet.
  final VoidCallback onOpenBoard;

  /// The open source licenses, from the "O aplikacji" sheet.
  final VoidCallback onOpenLicenses;

  /// The app's log, hidden behind taps on the version number.
  final VoidCallback onOpenLogs;

  /// Cards of other features (household e-mail, Google Calendar, Cookidoo), composed in the route.
  final List<Widget> connections;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings;
    final settings = ref.watch(settingsProvider);
    final notifier = ref.watch(settingsProvider.notifier);
    final household = ref.watch(householdStateProvider).value;
    return AppScreen(
      title: t.title,
      onBack: onBack,
      wide: true,
      slivers: [
        SliverToBoxAdapter(
          child: MasonryColumns(
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.appearance.title, style: context.typo.section),
                    const Gap(AppSpacing.md),
                    AppSegmentedControl(
                      segments: [
                        (ThemeMode.system, t.appearance.themeSystem),
                        (ThemeMode.light, t.appearance.themeLight),
                        (ThemeMode.dark, t.appearance.themeDark),
                      ],
                      selected: settings.themeMode,
                      onChanged: notifier.setThemeMode,
                    ),
                    const Gap(AppSpacing.lg),
                    Text(t.language.title, style: context.typo.section),
                    const Gap(AppSpacing.md),
                    AppSegmentedControl<AppLocale?>(
                      segments: [
                        (null, t.language.device),
                        (AppLocale.pl, t.language.pl),
                        (AppLocale.en, t.language.en),
                      ],
                      selected: settings.followDevice ? null : settings.locale,
                      onChanged: notifier.setLocale,
                    ),
                    const Gap(AppSpacing.lg),
                    Text(t.haptics.title, style: context.typo.section),
                    const Gap(AppSpacing.xs),
                    Text(t.haptics.hint, style: context.typo.secondary),
                    const Gap(AppSpacing.md),
                    AppSegmentedControl<bool>(
                      segments: [(true, t.haptics.on), (false, t.haptics.off)],
                      selected: settings.haptics,
                      onChanged: (enabled) => notifier.setHaptics(enabled: enabled),
                    ),
                    const Gap(AppSpacing.lg),
                    Text(t.tasksWidget.title, style: context.typo.section),
                    const Gap(AppSpacing.xs),
                    Text(t.tasksWidget.hint, style: context.typo.secondary),
                    const Gap(AppSpacing.md),
                    AppSegmentedControl<bool>(
                      segments: [(true, t.tasksWidget.always), (false, t.tasksWidget.datedOnly)],
                      selected: settings.widgetUndatedTasks,
                      onChanged: (enabled) => notifier.setWidgetUndatedTasks(enabled: enabled),
                    ),
                  ],
                ),
              ),
              if (household != null) HouseholdCard(state: household, onOpenRatios: onOpenRatios),
            ],
          ),
        ),
        const SliverGap(AppSpacing.md),
        if (connections.isNotEmpty) ...[
          SliverToBoxAdapter(child: Text(t.connections, style: context.typo.section)),
          const SliverGap(AppSpacing.sm),
          SliverToBoxAdapter(child: MasonryColumns(children: connections)),
          const SliverGap(AppSpacing.md),
        ],
        SliverToBoxAdapter(
          child: MasonryColumns(
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CardHeader(icon: AppIcons.deviceTablet, title: t.board.title),
                    const Gap(AppSpacing.sm),
                    Text(t.board.hint, style: context.typo.secondary),
                    const Gap(AppSpacing.md),
                    AppButton(
                      label: t.board.open,
                      icon: AppIcons.arrowsOut,
                      size: AppButtonSize.small,
                      variant: AppButtonVariant.soft,
                      onPressed: onOpenBoard,
                    ),
                  ],
                ),
              ),
              const AssistantCard(),
              const ExportCard(),
              AboutCard(
                onOpenLogs: onOpenLogs,
                onOpenAbout: () => showAppSheet<void>(
                  context,
                  title: t.about.title,
                  builder: (sheetContext) => AboutSheet(
                    onOpenLicenses: () {
                      Navigator.of(sheetContext).pop();
                      onOpenLicenses();
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        const SliverGap(AppSpacing.md),
        SliverToBoxAdapter(
          child: ReadingWidth(
            child: AppButton(
              label: t.signOut,
              variant: AppButtonVariant.outlined,
              onPressed: () => ref.read(authProvider.notifier).signOut(),
            ),
          ),
        ),
        const SliverGap(AppSpacing.sm),
        SliverToBoxAdapter(
          child: ReadingWidth(
            child: DeleteAccountButton(
              household: household,
              onDelete: ref.watch(accountActionsProvider.notifier).delete,
            ),
          ),
        ),
      ],
    );
  }
}
