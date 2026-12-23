import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/household_config.dart";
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
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/member_avatar.dart";
import "household_name_sheet.dart";
import "leave_household_sheet.dart";
import "profile_photo_sheet.dart";

/// Household name, its people (who settles the expenses and who doesn't), the ratio and a new invitation code while
/// there is room, and the way out of the household.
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
          Row(
            children: [
              Expanded(child: Text(household?.name ?? t.title, style: context.typo.section)),
              if (household != null)
                AppIconButton(
                  icon: AppIcons.pencilSimple,
                  tooltip: t.rename,
                  onPressed: () => showAppSheet<void>(
                    context,
                    title: t.rename,
                    builder: (_) => HouseholdNameSheet(name: household.name),
                  ),
                ),
            ],
          ),
          const Gap(AppSpacing.md),
          for (final member in state.members) ...[
            Row(
              children: [
                MemberAvatar(member: member),
                const Gap(AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(member.name, style: context.typo.bodyStrong),
                      if (state.members.length > 2)
                        Text(
                          state.slotOf(member.id) == null ? t.outsideSettlement : t.settles,
                          style: context.typo.caption.copyWith(color: context.appColors.inkMuted),
                        ),
                    ],
                  ),
                ),
                if (member.id == state.me?.id)
                  AppIconButton(
                    icon: AppIcons.camera,
                    tooltip: context.t.settings.profilePhoto.title,
                    onPressed: () => showAppSheet<void>(
                      context,
                      title: context.t.settings.profilePhoto.title,
                      builder: (_) => ProfilePhotoSheet(me: member),
                    ),
                  ),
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
          if (state.hasRoom) ...[
            const Gap(AppSpacing.md),
            Text(switch ((state.memberBySlot(MemberSlot.a), state.memberBySlot(MemberSlot.b))) {
              (final a?, final b?) => t.inviteMore(a: a.name, b: b.name),
              _ => t.waitingForPartner,
            }, style: context.typo.secondary),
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
                HouseholdException(reason: HouseholdError.householdFull) => t.householdFull(
                  max: HouseholdConfig.maxMembers,
                ),
                _ => t.inviteError,
              }, style: context.typo.caption.copyWith(color: context.appColors.danger)),
            ],
          ],
          if (state.joined) ...[
            const Gap(AppSpacing.md),
            AppButton(
              label: t.leave.button,
              icon: AppIcons.signOut,
              size: AppButtonSize.small,
              variant: AppButtonVariant.outlined,
              onPressed: () => showAppSheet<void>(
                context,
                title: t.leave.title(name: household?.name ?? t.title),
                builder: (_) => const LeaveHouseholdSheet(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
