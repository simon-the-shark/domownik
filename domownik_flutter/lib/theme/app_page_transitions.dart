import "package:material_ui/material_ui.dart";

import "../config/motion_config.dart";

/// The one page transition for every platform: the new page slides in from the right with a light fade.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Duration get transitionDuration => MotionConfig.page;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: MotionConfig.curve,
      reverseCurve: MotionConfig.curve.flipped,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(begin: const Offset(MotionConfig.pageSlide, 0), end: Offset.zero).animate(curved),
        child: child,
      ),
    );
  }
}
