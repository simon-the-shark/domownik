import "package:flutter/widgets.dart";
import "package:skeletonizer/skeletonizer.dart";

import "../theme/theme_context.dart";

/// [child] as a skeleton until its data is [read] the first time, where showing it right away would claim something
/// untrue ("the list is empty"). It stands still: local data comes in a moment, and a shimmer would only flash.
class UntilRead extends StatelessWidget {
  const UntilRead({required this.read, required this.child, super.key});

  final bool read;
  final Widget child;

  @override
  Widget build(BuildContext context) => Skeletonizer(
    enabled: !read,
    effect: SolidColorEffect(color: context.appColors.line),
    child: child,
  );
}
