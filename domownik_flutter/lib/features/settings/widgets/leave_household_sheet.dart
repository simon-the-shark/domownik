import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/spacing_config.dart";
import "../../../hooks/use_async_action.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";

/// Asks before leaving the household and says what happens to the data. Once the household is gone from the phone, the
/// router replaces the whole screen (this sheet with it) with onboarding.
class LeaveHouseholdSheet extends HookConsumerWidget {
  const LeaveHouseholdSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.settings.household.leave;
    final action = useAsyncAction();
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.access, style: context.typo.body),
          const Gap(AppSpacing.sm),
          Text(t.stays, style: context.typo.body),
          const Gap(AppSpacing.sm),
          Text(t.lastPerson, style: context.typo.secondary),
          if (action.error case final error?) ...[
            const Gap(AppSpacing.md),
            Text(
              error is NotSyncedException ? t.notSynced : t.error,
              style: context.typo.secondary.copyWith(color: context.appColors.danger),
            ),
          ],
          const Gap(AppSpacing.lg),
          AppButton(
            label: action.busy ? t.working : t.confirm,
            expand: true,
            onPressed: action.busy ? null : () => action.run(() => ref.read(householdActionsProvider.notifier).leave()),
          ),
          const Gap(AppSpacing.sm),
          AppButton(
            label: context.t.common.cancel,
            variant: AppButtonVariant.text,
            expand: true,
            onPressed: action.busy ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
