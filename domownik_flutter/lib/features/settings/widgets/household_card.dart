import "dart:async";

import "package:domownik_client/domownik_client.dart";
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
import "../../../widgets/confirm_sheet.dart";
import "../../../widgets/copy_text.dart";
import "../../../widgets/member_avatar.dart";
import "household_name_sheet.dart";
import "profile_photo_sheet.dart";

/// Household name, its people (who settles the expenses and who doesn't), the ratio and a new invitation code while
/// there is room, taking someone out, giving a free side of the settlement to someone, and the way out of the household.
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
    final actions = ref.watch(householdActionsProvider.notifier);
    final household = state.household;

    void openRemove(Member member) => unawaited(
      showAppSheet<void>(
        context,
        title: t.remove.title(name: member.name),
        builder: (_) => ConfirmSheet(
          paragraphs: [
            t.remove.access(name: member.name),
            t.remove.stays,
          ],
          confirm: t.remove.confirm,
          working: t.remove.working,
          errorText: (error) => switch (error) {
            HouseholdException(reason: HouseholdError.notAllowed) => t.remove.notAllowed,
            _ => t.remove.error,
          },
          onConfirm: () => actions.removeMember(member),
        ),
      ),
    );

    void openSettle(Member member) => unawaited(
      showAppSheet<void>(
        context,
        title: t.settle.title(name: member.name),
        builder: (_) => ConfirmSheet(
          paragraphs: [
            t.settle.now(name: member.name),
            t.settle.before(name: member.name),
          ],
          confirm: t.settle.confirm,
          working: t.settle.working,
          errorText: (_) => context.t.common.saveError,
          onConfirm: () => actions.settleWith(member),
        ),
      ),
    );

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
                if (state.canRemove(member))
                  AppIconButton(
                    icon: AppIcons.userMinus,
                    tooltip: t.remove.button(name: member.name),
                    onPressed: () => openRemove(member),
                  ),
              ],
            ),
            if (state.canSettleWith(member))
              AppButton(
                label: t.settle.button(name: member.name),
                icon: AppIcons.scales,
                size: AppButtonSize.small,
                variant: AppButtonVariant.soft,
                onPressed: () => openSettle(member),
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
                    onPressed: () => copyText(context, value),
                  ),
                ],
              )
            else
              AppButton(
                label: t.newInvite,
                size: AppButtonSize.small,
                variant: AppButtonVariant.soft,
                onPressed: action.busy ? null : () => action.run(() async => code.value = await actions.createInvite()),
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
                builder: (_) => ConfirmSheet(
                  paragraphs: state.others.isEmpty ? [t.leave.lastPerson] : [t.leave.access, t.leave.stays],
                  confirm: t.leave.confirm,
                  working: t.leave.working,
                  errorText: (error) => error is NotSyncedException ? context.t.common.notSynced : t.leave.error,
                  onConfirm: actions.leave,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
