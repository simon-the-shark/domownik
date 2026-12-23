import "dart:math" as math;

import "package:flutter/foundation.dart";
import "package:flutter/rendering.dart";
import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";

/// Cards of different heights in as many equal columns as fit, each going where there is the most room left, so
/// they still read from the left. With room for one column it is a plain column. Everything is laid out at once: for
/// a long list use `SliverCards`.
class MasonryColumns extends MultiChildRenderObjectWidget {
  const MasonryColumns({
    required super.children,
    this.spacing = AppSpacing.md,
    this.minColumnWidth = AppSizes.cardMin,
    super.key,
  });

  /// Between columns and between the cards of one column. A card with no height takes no spacing either.
  final double spacing;
  final double minColumnWidth;

  static int columnsFor(double width, {required double spacing, double minColumnWidth = AppSizes.cardMin}) =>
      math.max(1, (width + spacing) ~/ (minColumnWidth + spacing));

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderMasonry(spacing, minColumnWidth);

  @override
  void updateRenderObject(BuildContext context, covariant RenderObject renderObject) {
    if (renderObject is! _RenderMasonry) return;
    renderObject.update(spacing, minColumnWidth);
  }
}

class _MasonryParentData extends ContainerBoxParentData<RenderBox> {}

class _RenderMasonry extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _MasonryParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _MasonryParentData> {
  _RenderMasonry(this._spacing, this._minColumnWidth);

  double _spacing;
  double _minColumnWidth;

  void update(double spacing, double minColumnWidth) {
    if (spacing == _spacing && minColumnWidth == _minColumnWidth) return;
    _spacing = spacing;
    _minColumnWidth = minColumnWidth;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _MasonryParentData) child.parentData = _MasonryParentData();
  }

  /// Measures the children with [layoutChild] and returns the height of the tallest column.
  double _arrange(double width, ChildLayouter layoutChild, {void Function(RenderBox child, Offset offset)? place}) {
    final count = MasonryColumns.columnsFor(width, spacing: _spacing, minColumnWidth: _minColumnWidth);
    final columnWidth = (width - _spacing * (count - 1)) / count;
    final heights = List<double>.filled(count, 0);
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final height = layoutChild(child, BoxConstraints.tightFor(width: columnWidth)).height;
      var column = 0;
      for (var index = 1; index < count; index++) {
        // Nearly equal columns count as equal, so a row of similar cards is filled from the left.
        if (heights[index] < heights[column] - precisionErrorTolerance) column = index;
      }
      final top = heights[column] == 0 || height == 0 ? heights[column] : heights[column] + _spacing;
      place?.call(child, Offset(column * (columnWidth + _spacing), top));
      heights[column] = top + height;
    }
    return heights.reduce(math.max);
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) => constraints.constrain(
    Size(constraints.maxWidth, _arrange(constraints.maxWidth, ChildLayoutHelper.dryLayoutChild)),
  );

  @override
  void performLayout() {
    final height = _arrange(
      constraints.maxWidth,
      ChildLayoutHelper.layoutChild,
      place: (child, offset) => (child.parentData! as _MasonryParentData).offset = offset,
    );
    size = constraints.constrain(Size(constraints.maxWidth, height));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) => defaultPaint(context, offset);
}
