import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";

/// Keeps a control (a search field, a segmented control) at the width of one column on a wide screen, where stretching
/// it from edge to edge would look odd.
class ReadingWidth extends StatelessWidget {
  const ReadingWidth({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: AppSizes.contentMax),
      child: child,
    ),
  );
}
