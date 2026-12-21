import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/inbox_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/pressable.dart";
import "../../../widgets/status_badge.dart";

class MoreScreen extends ConsumerWidget {
  const MoreScreen({
    required this.onOpenRecipes,
    required this.onOpenMedicine,
    required this.onOpenTrips,
    required this.onOpenNotes,
    required this.onOpenDeadlines,
    required this.onOpenCharges,
    required this.onOpenApartment,
    required this.onOpenReport,
    required this.onOpenInbox,
    required this.onOpenSettings,
    super.key,
  });

  final VoidCallback onOpenRecipes;
  final VoidCallback onOpenMedicine;
  final VoidCallback onOpenTrips;
  final VoidCallback onOpenNotes;
  final VoidCallback onOpenDeadlines;
  final VoidCallback onOpenCharges;

  /// The apartment with its housing community (ToMojDom).
  final VoidCallback onOpenApartment;
  final VoidCallback onOpenReport;

  /// "Do przejrzenia": what came to the household e-mail.
  final VoidCallback onOpenInbox;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.more;
    final pending = ref.watch(pendingInboxProvider).value?.length ?? 0;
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
                _ModuleLink(icon: AppIcons.suitcaseRolling, label: t.modules.trips, onTap: onOpenTrips),
                _ModuleLink(icon: AppIcons.notepad, label: t.modules.notes, onTap: onOpenNotes),
                _ModuleLink(icon: AppIcons.shieldCheck, label: t.modules.deadlines, onTap: onOpenDeadlines),
                _ModuleLink(icon: AppIcons.repeat, label: t.modules.charges, onTap: onOpenCharges),
                _ModuleLink(icon: AppIcons.buildingApartment, label: t.modules.apartment, onTap: onOpenApartment),
                _ModuleLink(icon: AppIcons.chartBar, label: t.modules.report, onTap: onOpenReport),
              ],
            ),
          ),
        ),
        const SliverGap(AppSpacing.md),
        SliverToBoxAdapter(
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.xs),
            child: Column(
              children: [
                _ModuleLink(
                  icon: AppIcons.tray,
                  label: t.modules.inbox,
                  onTap: onOpenInbox,
                  badge: pending == 0
                      ? null
                      : StatusBadge(
                          label: t.inboxBadge(n: pending),
                          tone: StatusTone.warning,
                        ),
                ),
                _ModuleLink(icon: AppIcons.gear, label: t.modules.settings, onTap: onOpenSettings),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ModuleLink extends StatelessWidget {
  const _ModuleLink({required this.icon, required this.label, required this.onTap, this.badge});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? badge;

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
            if (badge case final badge?) ...[badge, const Gap(AppSpacing.sm)],
            Icon(AppIcons.caretRight, size: AppSizes.iconSmall, color: c.inkMuted),
          ],
        ),
      ),
    );
  }
}
