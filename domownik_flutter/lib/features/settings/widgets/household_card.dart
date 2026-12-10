import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_async_action.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/format_ratio.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/person_avatar.dart";

/// Household name, both people, the ratio and a new invitation code while the second person is missing.
class HouseholdCard extends HookConsumerWidget {
  const HouseholdCard({required this.state, required this.onOpenRatios, super.key});

  final HouseholdState state;

  /// The ratio and its exceptions per category.
  final VoidCallback onOpenRatios;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings.household;
    final code = useState<String?>(null);
    final action = useAsyncAction();
    final household = state.household;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(household?.name ?? t.title, style: context.typo.section),
          const Gap(AppSpacing.md),
          for (final member in state.members) ...[
            Row(
              children: [
                PersonAvatar(slot: member.personSlot, initial: member.initial),
                const Gap(AppSpacing.md),
                Expanded(child: Text(member.name, style: context.typo.bodyStrong)),
              ],
            ),
            const Gap(AppSpacing.sm),
          ],
          Row(
            children: [
              Expanded(child: Text("${t.ratio}: ${formatRatio(state.ratioA)}", style: context.typo.secondary)),
              AppButton(
                label: t.changeRatio,
                size: AppButtonSize.small,
                variant: AppButtonVariant.text,
                onPressed: onOpenRatios,
              ),
            ],
          ),
          if (state.partner == null) ...[
            const Gap(AppSpacing.md),
            Text(t.waitingForPartner, style: context.typo.secondary),
            const Gap(AppSpacing.sm),
            if (code.value case final value?)
              Row(
                children: [
                  Expanded(
                    child: Text(value, style: context.typo.title.copyWith(color: context.appColors.cobalt)),
                  ),
                  AppButton(
                    label: context.t.common.copy,
                    icon: AppIcons.copy,
                    size: AppButtonSize.small,
                    variant: AppButtonVariant.soft,
                    onPressed: () => Clipboard.setData(ClipboardData(text: value)),
                  ),
                ],
              )
            else
              AppButton(
                label: t.newInvite,
                size: AppButtonSize.small,
                variant: AppButtonVariant.soft,
                onPressed: action.busy
                    ? null
                    : () => action.run(
                        () async => code.value = await ref.read(householdActionsProvider.notifier).createInvite(),
                      ),
              ),
            if (action.error case final error?) ...[
              const Gap(AppSpacing.xs),
              Text(switch (error) {
                HouseholdException(reason: HouseholdError.householdFull) => t.householdFull,
                _ => t.inviteError,
              }, style: context.typo.caption.copyWith(color: context.appColors.danger)),
            ],
          ],
        ],
      ),
    );
  }
}
