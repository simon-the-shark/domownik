import "package:domownik/config/spacing_config.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/widgets/app_screen.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../testing/pump_app.dart";

const _phone = Size(390, 844);
const _tablet = Size(820, 1180);
const _desktop = Size(1440, 900);

class _Counter extends HookWidget {
  const _Counter();

  @override
  Widget build(BuildContext context) {
    final count = useState(0);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => count.value++,
      child: SizedBox(height: 80, width: double.infinity, child: Text("count ${count.value}")),
    );
  }
}

void main() {
  Rect text(WidgetTester tester, String value) => tester.getRect(find.text(value));

  Widget screen({bool sideFirst = false}) => AppScreen(
    title: "Tytuł",
    sideFirst: sideFirst,
    slivers: const [SliverToBoxAdapter(child: _Counter())],
    side: const [SliverToBoxAdapter(child: Text("bok"))],
  );

  testWidgets("the side goes below the content on a phone and next to it on a desktop", (tester) async {
    await pumpApp(tester, screen(), window: _phone);
    expect(text(tester, "bok").top, greaterThanOrEqualTo(text(tester, "count 0").bottom));

    useWindowSize(tester, _desktop);
    await tester.pump();
    expect(text(tester, "bok").top, text(tester, "count 0").top);
    expect(text(tester, "bok").left, greaterThan(text(tester, "count 0").right));
  });

  testWidgets("sideFirst puts the side above on a phone and on the left on a desktop", (tester) async {
    await pumpApp(tester, screen(sideFirst: true), window: _phone);
    expect(text(tester, "bok").bottom, lessThanOrEqualTo(text(tester, "count 0").top));

    useWindowSize(tester, _desktop);
    await tester.pump();
    expect(text(tester, "bok").right, lessThan(text(tester, "count 0").left));
  });

  testWidgets("resizing the window keeps the state of the content", (tester) async {
    await pumpApp(tester, screen(), window: _phone);
    await act.tap(spot<_Counter>());
    await tester.pump();
    for (final size in [_desktop, _tablet, _phone]) {
      useWindowSize(tester, size);
      await tester.pump();
      spotText("count 1").existsOnce();
    }
  });

  testWidgets("one column stays readable in a wide window, wide content gets more room", (tester) async {
    for (final (wide, expected) in [(false, AppSizes.contentMax), (true, AppSizes.contentWide)]) {
      await pumpApp(
        tester,
        AppScreen(
          title: "Tytuł",
          wide: wide,
          slivers: const [SliverToBoxAdapter(child: SizedBox(key: ValueKey("content"), height: 40))],
        ),
        window: _desktop,
      );
      final content = tester.getRect(find.byKey(const ValueKey("content")));
      expect(content.width, expected);
      expect(content.center.dx, _desktop.width / 2);
    }
  });

  testWidgets("the back button is above the title on a phone and next to it with more room", (tester) async {
    await pumpApp(
      tester,
      AppScreen(title: "Tytuł", onBack: () {}, slivers: const []),
      window: _phone,
    );
    final back = find.bySemanticsLabel(t.common.back);
    expect(tester.getRect(back).bottom, lessThan(text(tester, "Tytuł").top));

    useWindowSize(tester, _tablet);
    await tester.pump();
    expect(tester.getRect(back).right, lessThan(text(tester, "Tytuł").left));
    expect(tester.getRect(back).center.dy, moreOrLessEquals(text(tester, "Tytuł").center.dy, epsilon: 1));
  });
}
