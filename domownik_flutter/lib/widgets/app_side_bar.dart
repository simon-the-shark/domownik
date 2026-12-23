import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../config/spacing_config.dart";
import "../i18n/strings.g.dart";
import "../theme/theme_context.dart";
import "../utils/window_size.dart";
import "app_shapes.dart";
import "app_tab_bar.dart";
import "pressable.dart";

/// A screen under "Więcej" listed in the side bar. Its badge stands at the end of the row (things to
/// review).
typedef AppSideBarModule = ({IconData icon, String label, bool active, VoidCallback onTap, Widget? badge});

/// The navigation next to the content (docs/design/components/TabBar.md): a rail with the tabs in a medium window, a
/// side bar with the tabs and the [modules] in a wide one. It does not navigate itself.
class AppSideBar extends StatelessWidget {
  const AppSideBar({
    required this.items,
    required this.currentIndex,
    required this.onSelect,
    this.modules = const [],
    super.key,
  });

  final List<AppTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final List<AppSideBarModule> modules;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final wide = context.windowSize == WindowSize.wide;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(right: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        right: false,
        child: SizedBox(
          width: wide ? AppSizes.sideBar : AppSizes.rail,
          child: SingleChildScrollView(
            padding: wide
                ? const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.lg)
                : const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: wide ? _full(context) : _rail()),
          ),
        ),
      ),
    );
  }

  List<Widget> _rail() => [
    for (final (index, item) in items.indexed)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
        child: AppTab(item: item, active: index == currentIndex, onTap: () => onSelect(index)),
      ),
  ];

  List<Widget> _full(BuildContext context) {
    final onModule = modules.any((module) => module.active);
    return [
      Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.lg),
        child: Text(context.t.common.appName, style: context.typo.title.copyWith(color: context.appColors.cobalt)),
      ),
      for (final (index, item) in items.indexed)
        _Row(
          icon: index == currentIndex && !onModule ? item.activeIcon : item.icon,
          label: item.label,
          active: index == currentIndex && !onModule,
          onTap: () => onSelect(index),
        ),
      if (modules.isNotEmpty) ...[
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
          child: SizedBox(
            height: AppSizes.hairline,
            child: ColoredBox(color: context.appColors.line),
          ),
        ),
        for (final module in modules)
          _Row(icon: module.icon, label: module.label, active: module.active, onTap: module.onTap, badge: module.badge),
      ],
    ];
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.active, required this.onTap, this.badge});

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final shape = AppShapes.rounded(AppRadius.sm);
    final badge = this.badge;
    return Semantics(
      selected: active,
      child: Pressable(
        onTap: onTap,
        shape: shape,
        semanticLabel: label,
        child: DecoratedBox(
          decoration: ShapeDecoration(shape: shape, color: active ? c.cobaltSoft : null),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.sideBarRow),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Row(
                children: [
                  Icon(icon, size: AppSizes.icon, color: active ? c.cobalt : c.inkMuted),
                  const Gap(AppSpacing.md),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Text(
                        label,
                        style: context.typo.button.copyWith(color: active ? c.cobalt : c.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  ?badge,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
