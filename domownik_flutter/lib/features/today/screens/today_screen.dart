import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/active_deadlines_provider.dart";
import "../../../providers/medicines_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../utils/dates.dart";
import "../../../utils/deadline_labels.dart";
import "../../../utils/medicine_dates.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/module_tile.dart";
import "../../../widgets/module_tone.dart";
import "../../../widgets/status_badge.dart";

/// The day at a glance. For now: the modules that have no tab of their own, with their most urgent item.
class TodayScreen extends ConsumerWidget {
  const TodayScreen({
    required this.onOpenRecipes,
    required this.onOpenDeadlines,
    required this.onOpenMedicine,
    super.key,
  });

  final VoidCallback onOpenRecipes;
  final VoidCallback onOpenDeadlines;
  final VoidCallback onOpenMedicine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t;
    final next = ref.watch(activeDeadlinesProvider).value?.firstOrNull;
    final nextDays = next == null ? null : daysFromToday(readDay(next.dueOn));
    final medicines = ref.watch(medicinesProvider).value ?? const IListConst<Medicine>([]);
    final purchase = nextMedicinePurchase(medicines);
    final purchaseDays = purchase == null ? null : daysFromToday(readDay(purchase.nextPurchaseOn!));
    final expired = expiredMedicineCount(medicines);
    final tiles = [
      ModuleTile(
        tone: ModuleTone.deadlines,
        icon: AppIcons.shieldCheck,
        title: t.today.modules.deadlines,
        status: next == null ? t.today.modules.deadlinesEmpty : "${next.title} · ${formatDay(readDay(next.dueOn))}",
        badge: nextDays != null && nextDays <= deadlineWarningDays
            ? StatusBadge(
                label: nextDays < 0 ? t.deadlines.overdue : t.common.inDays(n: nextDays),
                tone: nextDays < 0 ? StatusTone.danger : StatusTone.warning,
              )
            : null,
        onTap: onOpenDeadlines,
      ),
      ModuleTile(
        tone: ModuleTone.medicine,
        icon: AppIcons.firstAidKit,
        title: t.today.modules.medicine,
        status: purchase == null
            ? t.today.modules.medicineEmpty
            : t.today.modules.medicineNext(
                name: purchase.name,
                when: t.common.inDays(n: purchaseDays!),
              ),
        badge: expired > 0
            ? StatusBadge(
                label: t.today.modules.medicineExpired(n: expired),
                tone: StatusTone.danger,
              )
            : purchaseDays != null && purchaseDays <= _purchaseWarningDays
            ? StatusBadge(
                label: t.common.inDays(n: purchaseDays),
                tone: StatusTone.warning,
              )
            : null,
        onTap: onOpenMedicine,
      ),
      ModuleTile(
        tone: ModuleTone.kitchen,
        icon: AppIcons.cookingPot,
        title: t.today.modules.recipes,
        status: t.today.modules.recipesStatus,
        onTap: onOpenRecipes,
      ),
    ];
    return AppScreen(
      title: t.today.title,
      slivers: [
        for (var index = 0; index < tiles.length; index += _columns) ...[
          SliverToBoxAdapter(
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var column = 0; column < _columns; column++) ...[
                    if (column > 0) const Gap(AppSpacing.sm),
                    Expanded(child: index + column < tiles.length ? tiles[index + column] : const SizedBox.shrink()),
                  ],
                ],
              ),
            ),
          ),
          const SliverGap(AppSpacing.sm),
        ],
      ],
    );
  }
}

const _columns = 2;

/// Days before the next diabetes purchase when Dziś starts showing a badge.
const _purchaseWarningDays = 7;
