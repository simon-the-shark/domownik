import "package:material_ui/material_ui.dart";

import "theme_context.dart";

/// The native page transitions of each platform (Cupertino with edge swipe-back on iOS/macOS, predictive back on
/// Android), with every page painted on the screen background.
///
/// There is no Scaffold, so a page is transparent by itself: without the background, the page below shows through
/// the one sliding in or out (most visibly during the iOS swipe-back).
abstract class AppPageTransitions {
  static PageTransitionsTheme theme() => PageTransitionsTheme(
    builders: {
      for (final MapEntry(:key, :value) in const PageTransitionsTheme().builders.entries)
        key: _OpaquePageTransitionsBuilder(value),
    },
  );
}

/// Delegates everything to [_inner] (durations, the transition of the page below, the back gesture) and only puts
/// the page on an opaque background before it is animated.
class _OpaquePageTransitionsBuilder extends PageTransitionsBuilder {
  const _OpaquePageTransitionsBuilder(this._inner);

  final PageTransitionsBuilder _inner;

  @override
  Duration get transitionDuration => _inner.transitionDuration;

  @override
  Duration get reverseTransitionDuration => _inner.reverseTransitionDuration;

  @override
  DelegatedTransitionBuilder? get delegatedTransition => _inner.delegatedTransition;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => _inner.buildTransitions<T>(
    route,
    context,
    animation,
    secondaryAnimation,
    ColoredBox(color: context.appColors.bg, child: child),
  );
}
