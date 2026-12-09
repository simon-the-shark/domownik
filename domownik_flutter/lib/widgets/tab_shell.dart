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
    required this.child,
    super.key,
  });

  final List<AppTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.appColors.bg,
    child: Column(
      children: [
        Expanded(
          child: MediaQuery.removePadding(context: context, removeBottom: true, child: child),
        ),
        AppTabBar(items: items, currentIndex: currentIndex, onSelect: onSelect),
      ],
    ),
  );
}
