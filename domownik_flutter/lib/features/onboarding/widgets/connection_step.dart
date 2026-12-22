import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_card.dart";
import "step_layout.dart";

/// Connecting an account (calendar, Cookidoo, …) with the feature's own card, which can wait for the settings.
class ConnectionStep extends StatelessWidget {
  const ConnectionStep({
    required this.title,
    required this.subtitle,
    required this.later,
    required this.card,
    required this.onNext,
    super.key,
  });

  final String title;
  final String subtitle;

  /// Shown when the route gave no [card].
  final String later;
  final Widget? card;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final t = context.t.onboarding;
    final card = this.card;
    return StepLayout(
      title: title,
      subtitle: subtitle,
      button: t.next,
      onButton: onNext,
      child: card == null
          ? AppCard(child: Text(later, style: context.typo.body))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                card,
                const Gap(AppSpacing.md),
                Text(t.skipHint, style: context.typo.secondary),
              ],
            ),
    );
  }
}
