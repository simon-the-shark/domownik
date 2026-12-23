import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";
import "app_card.dart";
import "card_header.dart";

/// An outside account in the settings (Cookidoo, ToMojDom, Google Calendar): what it is for, its state or sign-in form
/// in [children] and, below, what went wrong last.
class ConnectionCard extends StatelessWidget {
  const ConnectionCard({
    required this.icon,
    required this.title,
    required this.hint,
    required this.children,
    this.error,
    super.key,
  });

  final IconData icon;
  final String title;
  final String hint;
  final List<Widget> children;
  final String? error;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CardHeader(icon: icon, title: title),
        const Gap(AppSpacing.xs),
        Text(hint, style: context.typo.secondary),
        const Gap(AppSpacing.md),
        ...children,
        if (error case final error?) ...[
          const Gap(AppSpacing.sm),
          Text(error, style: context.typo.caption.copyWith(color: context.appColors.danger)),
        ],
      ],
    ),
  );
}
