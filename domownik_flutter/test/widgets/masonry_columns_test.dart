import "package:domownik/config/spacing_config.dart";
import "package:domownik/widgets/masonry_columns.dart";
import "package:domownik/widgets/sliver_cards.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";

import "../testing/pump_app.dart";

void main() {
  Widget card(int index, double height) => SizedBox(key: ValueKey(index), height: height);
  Rect rect(WidgetTester tester, int index) => tester.getRect(find.byKey(ValueKey(index)));

  test("as many columns as fit, at least one", () {
    int columns(double width) => MasonryColumns.columnsFor(width, spacing: AppSpacing.md);
    expect(columns(200), 1);
    expect(columns(AppSizes.cardMin * 2 + AppSpacing.md - 1), 1);
    expect(columns(AppSizes.cardMin * 2 + AppSpacing.md), 2);
    expect(columns(AppSizes.contentWide), 3);
  });

  testWidgets("a card goes under the shortest column, an empty one leaves no gap", (tester) async {
    await pumpApp(
      tester,
      SingleChildScrollView(
        child: MasonryColumns(children: [card(0, 100), card(1, 40), card(2, 0), card(3, 50), card(4, 10)]),
      ),
      window: const Size(812, 600),
    );
    const secondColumn = 412.0;
    expect(rect(tester, 0), const Rect.fromLTWH(0, 0, 400, 100));
    expect(rect(tester, 1), const Rect.fromLTWH(secondColumn, 0, 400, 40));
    expect(rect(tester, 3), const Rect.fromLTWH(secondColumn, 40 + AppSpacing.md, 400, 50));
    // The second column is 102 high by now, the first one 100.
    expect(rect(tester, 4).topLeft, const Offset(0, 100 + AppSpacing.md));
  });

  testWidgets("SliverCards is a plain list on a phone and a grid in a wide window", (tester) async {
    await pumpApp(
      tester,
      CustomScrollView(
        slivers: [
          SliverCards(children: [card(0, 60), card(1, 60)]),
        ],
      ),
    );
    expect(rect(tester, 1).topLeft, const Offset(0, 60 + AppSpacing.sm));

    useWindowSize(tester, const Size(1000, 700));
    await tester.pump();
    expect(rect(tester, 1).top, 0);
    expect(rect(tester, 1).left, greaterThan(rect(tester, 0).right));
  });
}
