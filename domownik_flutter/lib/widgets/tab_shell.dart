import "package:flutter/widgets.dart";

import "../theme/theme_context.dart";
import "app_tab_bar.dart";

/// The tab layout: branch content and our [AppTabBar]. It does not navigate itself. The camera button is in the
/// header of each tab screen, not here.
class TabShell extends StatelessWidget {
  const TabShell({
    required this.items,
    required this.currentIndex,
    required this.onSelect,
    required this.onBackToFirst,
    required this.child,
    super.key,
  });

  final List<AppTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  /// System back (Android) with nothing left to go back to in the current tab, when it isn't the first one.
  /// In the first tab the same gesture leaves the app.
  final VoidCallback onBackToFirst;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: currentIndex == 0,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && currentIndex != 0) onBackToFirst();
    },
    child: ColoredBox(
      color: context.appColors.bg,
      child: Column(
        children: [
          Expanded(
            child: MediaQuery.removePadding(context: context, removeBottom: true, child: child),
          ),
          AppTabBar(items: items, currentIndex: currentIndex, onSelect: onSelect),
        ],
      ),
    ),
  );
}
