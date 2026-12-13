import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";

/// Body of a form sheet: [child] scrolls, [footer] (the main action, e.g. "Zapisz") stays pinned at the bottom of the
/// sheet, so a long form never hides it below the fold.
class AppSheetBody extends StatelessWidget {
  const AppSheetBody({required this.child, required this.footer, super.key});

  final Widget child;
  final Widget footer;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Flexible(child: SingleChildScrollView(child: child)),
      DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.appColors.line)),
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: footer,
        ),
      ),
    ],
  );
}
