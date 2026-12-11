import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_shapes.dart";

/// Progress of the onboarding steps: a long cobalt pill for the current one.
class StepDots extends StatelessWidget {
  const StepDots({required this.current, required this.count, super.key});

  final int current;
  final int count;

  static const _dot = AppSpacing.sm + AppSpacing.xs;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          SizedBox(
            width: i == current ? _dot * 2.5 : _dot,
            height: _dot,
            child: DecoratedBox(
              decoration: ShapeDecoration(shape: AppShapes.pill, color: i == current ? c.cobalt : c.line),
            ),
          ),
          const Gap(AppSpacing.xs),
        ],
        const Gap(AppSpacing.sm),
        Expanded(
          child: Text(
            context.t.onboarding.step(current: current + 1, count: count),
            style: context.typo.button.copyWith(color: c.inkMuted),
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
