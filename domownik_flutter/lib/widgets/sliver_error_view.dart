import "package:flutter/widgets.dart";

import "error_view.dart";

/// [ErrorView] in place of a screen's content.
class SliverErrorView extends StatelessWidget {
  const SliverErrorView(this.error, {required this.stackTrace, super.key});

  final Object error;
  final StackTrace stackTrace;

  @override
  Widget build(BuildContext context) => SliverToBoxAdapter(child: ErrorView(error, stackTrace: stackTrace));
}
