import "package:clock/clock.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/apartment_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/pressable.dart";
import "../api/apartment_providers.dart";
import "../utils/apartment_ledger.dart";

/// On Dziś: the apartment's balance with the community, the monthly rent and news from the community. Nothing
/// until ToMojDom is connected (no balance synced yet).
class ApartmentCard extends ConsumerWidget {
  const ApartmentCard({required this.onOpen, super.key});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.apartment.card;
    final balances = ref.watch(apartmentBalancesProvider).value;
    if (balances == null || balances.isEmpty) return const SizedBox.shrink();
    final entries = ref.watch(apartmentEntriesProvider).value;
    final notices = ref.watch(apartmentNoticesProvider).value;
    final since = clock.now().toUtc().subtract(const Duration(days: ApartmentConfig.newsDays));
    final news = notices?.where((notice) => notice.createdAt.isAfter(since)).length ?? 0;
    final rent = entries == null ? null : currentCharge(entries).total;
    final balance = totalBalance(balances);
    final c = context.appColors;
    final (background, foreground, icon, headline) = switch (balance) {
      < 0 => (c.dangerSoft, c.onDangerSoft, AppIcons.warning, t.arrears(amount: formatMoney(-balance))),
      > 0 => (c.sageSoft, c.onSageSoft, AppIcons.buildingApartment, t.overpaid(amount: formatMoney(balance))),
      _ => (c.surface, c.ink, AppIcons.buildingApartment, t.settled),
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Pressable(
        onTap: onOpen,
        shape: AppShapes.rounded(AppRadius.md),
        semanticLabel: headline,
        child: AppCard(
          color: background,
          child: Row(
            children: [
              Icon(icon, size: AppSizes.icon, color: foreground),
              const Gap(AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(headline, style: context.typo.bodyStrong.copyWith(color: foreground)),
                    if (rent != null && rent > 0)
                      Text(
                        t.monthly(amount: formatMoney(rent)),
                        style: context.typo.secondary.copyWith(color: foreground),
                      ),
                    if (news > 0)
                      Text(
                        t.news(n: news),
                        style: context.typo.secondary.copyWith(color: foreground),
                      ),
                  ],
                ),
              ),
              Icon(AppIcons.caretRight, size: AppSizes.iconSmall, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}
