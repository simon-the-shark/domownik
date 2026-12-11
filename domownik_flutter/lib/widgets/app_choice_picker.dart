import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";
import "app_chip.dart";
import "app_segmented_control.dart";

/// One of a few options: a segmented control while they fit one row, wrapping chips when there are more (e.g. a list
/// per household member).
class AppChoicePicker<T> extends StatelessWidget {
  const AppChoicePicker({required this.segments, required this.selected, required this.onChanged, super.key});

  final List<(T value, String label)> segments;
  final T selected;
  // A callback typed by T is the point of this widget.
  // ignore: unsafe_variance
  final ValueChanged<T> onChanged;

  /// The most options shown as a segmented control.
  static const maxSegments = 3;

  @override
  Widget build(BuildContext context) {
    if (segments.length <= maxSegments) {
      return AppSegmentedControl<T>(segments: segments, selected: selected, onChanged: onChanged);
    }
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        for (final (value, label) in segments)
          AppChip(label: label, selected: value == selected, onTap: () => onChanged(value)),
      ],
    );
  }
}
