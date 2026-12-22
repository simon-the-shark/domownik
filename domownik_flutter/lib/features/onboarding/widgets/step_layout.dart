import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";

/// One onboarding step: what it is about and its content, with the main button pinned below so it never needs a scroll.
class StepLayout extends StatelessWidget {
  const StepLayout({
    required this.title,
    required this.subtitle,
    required this.button,
    required this.onButton,
    required this.child,
    this.header,
    this.error,
    super.key,
  });

  final String title;
  final String subtitle;
  final String button;

  /// Null disables the button.
  final VoidCallback? onButton;
  final Widget child;

  /// Above the title.
  final Widget? header;

  /// Why the button's action failed, right above it.
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final header = this.header;
    final error = this.error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (header != null) ...[
                  Align(alignment: Alignment.centerLeft, child: header),
                  const Gap(AppSpacing.xl),
                ],
                Semantics(header: true, child: Text(title, style: context.typo.screenTitle)),
                const Gap(AppSpacing.sm),
                Text(subtitle, style: context.typo.body.copyWith(color: c.inkMuted)),
                const Gap(AppSpacing.xl),
                child,
              ],
            ),
          ),
        ),
        if (error != null) ...[
          const Gap(AppSpacing.md),
          Text(
            error,
            style: context.typo.secondary.copyWith(color: c.danger),
            textAlign: TextAlign.center,
          ),
          const Gap(AppSpacing.md),
        ],
        AppButton(label: button, onPressed: onButton, expand: true),
      ],
    );
  }
}
