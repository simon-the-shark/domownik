import "package:flutter/widgets.dart";

import "../theme/theme_context.dart";
import "../utils/window_size.dart";
import "app_side_bar.dart";
import "app_tab_bar.dart";

/// The tab layout: branch content with our [AppTabBar] below it, or with an [AppSideBar] next to it when the window is
/// wider than a phone. It does not navigate itself. The camera button is in the
/// header of each tab screen, not here.
class TabShell extends StatelessWidget {
  const TabShell({
    required this.items,
    required this.currentIndex,
    required this.onSelect,
    required this.onBackToFirst,
    required this.child,
    this.modules = const [],
    super.key,
  });

  final List<AppTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  /// The screens under "Więcej", one click away in the side bar of a wide window.
  final List<AppSideBarModule> modules;

  /// System back (Android) with nothing left to go back to in the current tab, when it isn't the first one.
  /// In the first tab the same gesture leaves the app.
  final VoidCallback onBackToFirst;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final compact = context.windowSize == WindowSize.compact;
    return PopScope(
      canPop: currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && currentIndex != 0) onBackToFirst();
      },
      child: ColoredBox(
        color: context.appColors.bg,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!compact) AppSideBar(items: items, currentIndex: currentIndex, onSelect: onSelect, modules: modules),
            Expanded(
              child: Column(
                children: [
                  Expanded(
                    child: MediaQuery.removePadding(
                      context: context,
                      removeBottom: compact,
                      removeLeft: !compact,
                      child: child,
                    ),
                  ),
                  if (compact) AppTabBar(items: items, currentIndex: currentIndex, onSelect: onSelect),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
