import "package:flutter/widgets.dart";

import "../theme/app_icons.dart";
import "../theme/theme_context.dart";
import "app_tab_bar.dart";

/// The tab layout: branch content and our [AppTabBar] with the camera button in its middle. It does not navigate
/// itself.
class TabShell extends StatelessWidget {
  const TabShell({
    required this.items,
    required this.currentIndex,
    required this.onSelect,
    required this.cameraLabel,
    required this.onCamera,
    required this.child,
    super.key,
  });

  final List<AppTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final String cameraLabel;
  final VoidCallback onCamera;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.appColors.bg,
    child: Column(
      children: [
        Expanded(
          child: MediaQuery.removePadding(context: context, removeBottom: true, child: child),
        ),
        AppTabBar(
          items: items,
          currentIndex: currentIndex,
          onSelect: onSelect,
          action: (icon: AppIcons.camera, label: cameraLabel, onTap: onCamera),
        ),
      ],
    ),
  );
}
