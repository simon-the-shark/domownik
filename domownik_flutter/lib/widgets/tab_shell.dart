import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";
import "../theme/app_icons.dart";
import "../theme/theme_context.dart";
import "app_shapes.dart";
import "app_tab_bar.dart";
import "pressable.dart";

/// The tab layout: branch content, our [AppTabBar] and the floating "Aparat" button. It does not navigate itself.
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
  Widget build(BuildContext context) {
    final c = context.appColors;
    return ColoredBox(
      color: c.bg,
      child: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: MediaQuery.removePadding(context: context, removeBottom: true, child: child),
                ),
                Positioned(
                  right: AppSpacing.lg,
                  bottom: AppSpacing.lg,
                  child: _CameraButton(label: cameraLabel, onTap: onCamera),
                ),
              ],
            ),
          ),
          AppTabBar(items: items, currentIndex: currentIndex, onSelect: onSelect),
        ],
      ),
    );
  }
}

class _CameraButton extends StatelessWidget {
  const _CameraButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return Pressable(
      onTap: onTap,
      shape: AppShapes.pill,
      semanticLabel: label,
      child: DecoratedBox(
        decoration: ShapeDecoration(shape: AppShapes.pill, color: c.cobalt, shadows: context.floatShadow),
        child: SizedBox(
          height: AppSizes.cameraButton,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(AppIcons.camera, size: AppSizes.icon, color: c.onCobalt),
                  const SizedBox(width: AppSpacing.sm),
                  Text(label, style: context.typo.button.copyWith(color: c.onCobalt)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
