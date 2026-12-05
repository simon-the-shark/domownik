import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../i18n/strings.g.dart";
import "../theme/app_icons.dart";
import "../theme/theme_context.dart";

/// Shown in place of content that failed to load. Details stay in the logs (the error is already reported there).
class ErrorView extends StatelessWidget {
  const ErrorView(this.error, {required this.stackTrace, super.key});

  final Object error;
  final StackTrace stackTrace;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          Icon(AppIcons.warning, size: AppSizes.icon, color: c.danger),
          const Gap(AppSpacing.sm),
          Text(context.t.common.loadError, style: context.typo.body, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
