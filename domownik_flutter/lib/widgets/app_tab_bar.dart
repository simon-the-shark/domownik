import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";
import "pressable.dart";

typedef AppTabItem = ({IconData icon, IconData activeIcon, String label});

/// A button in the middle of the bar that runs an action instead of switching tabs (the camera).
typedef AppTabAction = ({IconData icon, String label, VoidCallback onTap});

/// Our own tab bar, identical on iOS and Android (docs/design/components/TabBar.md). It does not navigate itself.
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    required this.items,
    required this.currentIndex,
    required this.onSelect,
    required this.action,
    super.key,
  });

  final List<AppTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  /// Shown after the first half of [items].
  final AppTabAction action;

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
              for (final (index, item) in items.indexed) ...[
                if (index == items.length ~/ 2) _Action(action: action),
                Expanded(
                  child: _Tab(item: item, active: index == currentIndex, onTap: () => onSelect(index)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.item, required this.active, required this.onTap});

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
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: ExcludeSemantics(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(active ? item.activeIcon : item.icon, size: AppSizes.icon, color: color),
                const Gap(AppSpacing.xxs),
                Text(
                  item.label,
                  style: context.typo.caption.copyWith(color: color),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.action});

  final AppTabAction action;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      child: Pressable(
        onTap: action.onTap,
        shape: const CircleBorder(),
        semanticLabel: action.label,
        child: SizedBox.square(
          dimension: AppSizes.tap,
          child: DecoratedBox(
            decoration: ShapeDecoration(shape: const CircleBorder(), color: c.cobalt),
            child: Icon(action.icon, size: AppSizes.icon, color: c.onCobalt),
          ),
        ),
      ),
    );
  }
}
