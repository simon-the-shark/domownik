import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";
import "pressable.dart";

typedef AppTabItem = ({IconData icon, IconData activeIcon, String label});

/// Our own tab bar, identical on iOS and Android (docs/design/components/TabBar.md). It does not navigate itself.
class AppTabBar extends StatelessWidget {
  const AppTabBar({required this.items, required this.currentIndex, required this.onSelect, super.key});

  final List<AppTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.tabBar),
          child: Row(
            children: [
              for (final (index, item) in items.indexed)
                Expanded(
                  child: AppTab(item: item, active: index == currentIndex, onTap: () => onSelect(index)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One tab: icon over label, `cobalt` with a filled icon when active. Shared by the tab bar and the side rail.
class AppTab extends StatelessWidget {
  const AppTab({required this.item, required this.active, required this.onTap, super.key});

  /// Five labels share one row: with a big system font they grow only as far as they still fit whole.
  static const _maxTextScale = 1.3;

  final AppTabItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final color = active ? c.cobalt : c.inkMuted;
    return Semantics(
      selected: active,
      child: Pressable(
        onTap: onTap,
        shape: const RoundedRectangleBorder(),
        semanticLabel: item.label,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs, vertical: AppSpacing.sm),
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(active ? item.activeIcon : item.icon, size: AppSizes.icon, color: color),
                const Gap(AppSpacing.xxs),
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: _maxTextScale,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(item.label, style: context.typo.caption.copyWith(color: color), maxLines: 1),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
