import "package:flutter/widgets.dart";

import "../theme/theme_context.dart";

/// The small uppercase name of a group of rows.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text.toUpperCase(), style: context.typo.caption.copyWith(color: context.appColors.inkMuted));
}
