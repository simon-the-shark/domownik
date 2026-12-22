import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";

/// The top of a settings card: an icon with the title.
class CardHeader extends StatelessWidget {
  const CardHeader({required this.icon, required this.title, this.trailing, super.key});

  final IconData icon;
  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: AppSizes.icon, color: context.appColors.inkMuted),
      const Gap(AppSpacing.md),
      Expanded(child: Text(title, style: context.typo.section)),
      ?trailing,
    ],
  );
}
