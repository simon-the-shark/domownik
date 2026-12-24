import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";
import "../theme/theme_context.dart";
import "app_shapes.dart";
import "pressable.dart";

/// Pill segmented control on `surface-sunk`; the selected segment is a `surface` pill with `ink` text.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({required this.segments, required this.selected, required this.onChanged, super.key});

  final List<(T value, String label)> segments;
  final T selected;
  // A callback typed by T is the point of this widget.
  // ignore: unsafe_variance
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    return DecoratedBox(
      decoration: ShapeDecoration(shape: AppShapes.pill, color: c.surfaceSunk),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Row(
          children: [
            for (final (value, label) in segments)
              Expanded(
                child: Semantics(
                  selected: value == selected,
                  child: Pressable(
                    onTap: () => onChanged(value),
                    shape: AppShapes.pill,
                    semanticLabel: label,
                    child: DecoratedBox(
                      decoration: ShapeDecoration(shape: AppShapes.pill, color: value == selected ? c.surface : null),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: AppSizes.buttonSmall + AppSpacing.xs),
                        child: Center(
                          child: ExcludeSemantics(
                            // A big system font makes the label smaller rather than cut: two cut ones look alike.
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  label,
                                  style: context.typo.button.copyWith(color: value == selected ? c.ink : c.inkMuted),
                                  maxLines: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
