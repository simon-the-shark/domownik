import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";
import "masonry_columns.dart";

/// A list of cards that becomes a grid when there is room for more than one column (`AppScreen(wide: true)`). On a
/// phone it is a plain lazy list. Leaves [spacing] below every card, the last one too.
class SliverCards extends StatelessWidget {
  const SliverCards({required this.children, this.spacing = AppSpacing.sm, super.key});

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, constraints) => MasonryColumns.columnsFor(constraints.crossAxisExtent, spacing: spacing) == 1
        ? SliverList.list(
            children: [
              for (final child in children)
                Padding(
                  padding: EdgeInsets.only(bottom: spacing),
                  child: child,
                ),
            ],
          )
        : SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.only(bottom: spacing),
              child: MasonryColumns(
                spacing: spacing,
                // Wrapped, so the keys may repeat as they do in the list: the cards of a loading screen have no ids yet.
                children: [for (final child in children) Padding(padding: EdgeInsets.zero, child: child)],
              ),
            ),
          ),
  );
}
