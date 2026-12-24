import "dart:async";

import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/household_config.dart";
import "../../../config/spacing_config.dart";
import "../../../hooks/use_async_action.dart";
import "../../../i18n/strings.g.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/format_ratio.dart";
import "../../../widgets/app_segmented_control.dart";
import "step_layout.dart";

/// How the two people split the shared expenses; saving it ends onboarding.
class RatioStep extends HookConsumerWidget {
  const RatioStep({required this.ratioA, required this.onChanged, required this.onDone, super.key});

  /// Person A's share in basis points.
  final int ratioA;
  final ValueChanged<int> onChanged;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.onboarding;
    final action = useAsyncAction();

    Future<void> save() async {
      if (await action.run(() => ref.read(householdActionsProvider.notifier).setFirstRatio(ratioA))) onDone();
    }

    return StepLayout(
      title: t.ratio.title,
      subtitle: t.ratio.subtitle,
      button: t.done,
      onButton: action.busy ? null : () => unawaited(save()),
      error: action.error == null ? null : t.error,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(formatRatio(ratioA), style: context.typo.amount.copyWith(color: context.appColors.cobalt)),
          const Gap(AppSpacing.md),
          AppSegmentedControl<int>(
            segments: [for (final preset in HouseholdConfig.ratioPresets) (preset, formatRatio(preset))],
            selected: ratioA,
            onChanged: onChanged,
          ),
          const Gap(AppSpacing.md),
          Text(t.ratio.hint, style: context.typo.secondary),
        ],
      ),
    );
  }
}
