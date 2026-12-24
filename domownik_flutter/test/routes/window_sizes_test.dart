import "package:domownik/features/deadlines/deadlines.dart";
import "package:domownik/features/recipes/recipes.dart";
import "package:domownik/features/today/today.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/month_expenses_provider.dart";
import "package:domownik/providers/month_settlement_provider.dart";
import "package:domownik/providers/settlement_correction_provider.dart";
import "package:domownik/widgets/app_side_bar.dart";
import "package:domownik/widgets/app_tab_bar.dart";
import "package:domownik/widgets/tab_shell.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../testing/create_container.dart";
import "../testing/fake_household.dart";
import "../testing/pump_app.dart";
import "../testing/pump_router.dart";

const _phone = Size(390, 844);
const _smallPhone = Size(320, 568);
const _landscapePhone = Size(844, 390);
const _tablet = Size(820, 1180);
const _desktop = Size(1440, 900);

const _locations = [
  "/",
  "/search",
  "/shopping",
  "/calendar",
  "/expenses",
  "/expenses/new",
  "/expenses/charges",
  "/expenses/settlement",
  "/expenses/ratios",
  "/more",
  "/more/recipes",
  "/more/recipes/new",
  "/more/medicine",
  "/more/trips",
  "/more/notes",
  "/more/deadlines",
  "/more/apartment",
  "/more/report",
  "/more/inbox",
  "/more/settings",
  "/board",
];

void main() {
  // Not pumpAndSettle: screens still loading shimmer forever.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets("a tab bar on a phone, a rail on a tablet, the modules too on a desktop", (tester) async {
    await pumpRouterApp(tester, createContainer(overrides: widgetTestOverrides()), window: _phone);
    spot<AppTabBar>().existsOnce();
    spot<AppSideBar>().doesNotExist();

    useWindowSize(tester, _tablet);
    await settle(tester);
    spot<AppTabBar>().doesNotExist();
    spot<AppSideBar>().spotText(t.common.tabs.shopping).existsOnce();
    spot<AppSideBar>().spotText(t.more.modules.recipes).doesNotExist();

    useWindowSize(tester, _desktop);
    await settle(tester);
    spot<AppSideBar>().spotText(t.common.tabs.shopping).existsOnce();
    spot<AppSideBar>().spotText(t.more.modules.recipes).existsOnce();
  });

  testWidgets("the side bar switches between modules, back leads to Today", (tester) async {
    await pumpRouterApp(tester, createContainer(overrides: widgetTestOverrides()), window: _desktop);
    List<String> active() => [
      for (final module in tester.widget<AppSideBar>(find.byType(AppSideBar)).modules)
        if (module.active) module.label,
    ];
    expect(active(), isEmpty);

    await act.tap(spot<AppSideBar>().spotText(t.more.modules.recipes));
    await settle(tester);
    spot<RecipesScreen>().existsOnce();
    expect(active(), [t.more.modules.recipes]);

    await act.tap(spot<AppSideBar>().spotText(t.more.modules.deadlines));
    await settle(tester);
    spot<DeadlinesScreen>().existsOnce();
    spot<RecipesScreen>().doesNotExist();
    expect(active(), [t.more.modules.deadlines]);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(tester.widget<TabShell>(find.byType(TabShell)).currentIndex, 4);
    await tester.binding.handlePopRoute();
    await settle(tester);
    spot<TodayScreen>().existsOnce();
  });

  for (final size in [_smallPhone, _landscapePhone, _tablet, _desktop]) {
    testWidgets("every main screen fits in ${size.width.toInt()} × ${size.height.toInt()}", (tester) async {
      final container = createContainer(
        overrides: [
          ...widgetTestOverrides(),
          // Without a database it would load forever, which the report does not survive being left.
          monthExpensesProvider.overrideWith((ref, month) => Stream.value(const IListConst([]))),
          monthSettlementProvider.overrideWith((ref, month) => Stream.value(null)),
          settlementCorrectionProvider.overrideWith((ref, month) => Stream.value(0)),
        ],
      );
      final router = await pumpRouterApp(tester, container, window: size);
      for (final location in _locations) {
        router.go(location);
        await settle(tester);
        expect(tester.takeException(), isNull, reason: location);
      }
    });
  }
}
