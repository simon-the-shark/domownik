import "package:domownik/features/deadlines/deadlines.dart";
import "package:domownik/features/recipes/recipes.dart";
import "package:domownik/features/reports/reports.dart";
import "package:domownik/features/settings/settings.dart";
import "package:domownik/features/settlement/settlement.dart";
import "package:domownik/features/shopping/shopping.dart";
import "package:domownik/features/today/today.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/widgets/tab_shell.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../testing/create_container.dart";
import "../testing/fake_household.dart";
import "../testing/pump_router.dart";

void main() {
  /// Whether Android was asked to close the app, and whether back currently belongs to Flutter (predictive back).
  late bool closed;
  late bool? handlesBack;

  setUp(() {
    closed = false;
    handlesBack = null;
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == "SystemNavigator.pop") closed = true;
      if (call.method == "SystemNavigator.setFrameworkHandlesBack") handlesBack = call.arguments as bool;
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
  });

  // Not pumpAndSettle: screens still loading shimmer forever.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pump(WidgetTester tester, {String? location}) async {
    // Flutter tells Android who handles back only while the app is in the foreground.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final router = await pumpRouterApp(tester, createContainer(overrides: widgetTestOverrides()));
    if (location == null) return;
    router.go(location);
    await settle(tester);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await settle(tester);
  }

  T screen<T extends Widget>(WidgetTester tester) => tester.widget<T>(find.byType(T));
  int tab(WidgetTester tester) => screen<TabShell>(tester).currentIndex;

  testWidgets("a module opened from Today goes back to Today, then out of the app", (tester) async {
    await pump(tester);
    screen<TodayScreen>(tester).onOpenDeadlines();
    await settle(tester);
    spot<DeadlinesScreen>().existsOnce();
    expect(tab(tester), 0);
    expect(handlesBack, isTrue);

    await back(tester);
    spot<DeadlinesScreen>().doesNotExist();
    spot<TodayScreen>().existsOnce();
    expect(tab(tester), 0);
    expect(closed, isFalse);
    expect(handlesBack, isFalse);

    await back(tester);
    expect(closed, isTrue);
  });

  testWidgets("back on another tab's root returns to Today instead of closing the app", (tester) async {
    await pump(tester);
    for (final (index, label) in [
      t.common.tabs.shopping,
      t.common.tabs.calendar,
      t.common.tabs.expenses,
      t.common.tabs.more,
    ].indexed) {
      await act.tap(spot<TabShell>().spotText(label).last());
      await settle(tester);
      expect(tab(tester), index + 1);
      expect(handlesBack, isTrue, reason: label);

      await back(tester);
      expect(tab(tester), 0);
      expect(closed, isFalse, reason: label);
    }
  });

  testWidgets("a module opened from More goes back through More to Today", (tester) async {
    await pump(tester);
    await act.tap(spotText(t.common.tabs.more));
    await settle(tester);
    await act.tap(spotText(t.more.modules.settings));
    await settle(tester);
    spot<SettingsScreen>().existsOnce();
    expect(handlesBack, isTrue);

    await back(tester);
    spot<SettingsScreen>().doesNotExist();
    expect(tab(tester), 4);
    expect(handlesBack, isTrue);

    await back(tester);
    expect(tab(tester), 0);
    expect(closed, isFalse);
  });

  testWidgets("screens opened one from another go back one by one", (tester) async {
    await pump(tester);
    screen<TodayScreen>(tester).onOpenSettlement();
    await settle(tester);
    screen<SettlementScreen>(tester).onOpenReport();
    await settle(tester);
    spot<ReportScreen>().existsOnce();

    await back(tester);
    spot<SettlementScreen>().existsOnce();
    await back(tester);
    spot<TodayScreen>().existsOnce();
    expect(tab(tester), 0);
    expect(closed, isFalse);
  });

  testWidgets("a link that opens a module directly still leads back to Today", (tester) async {
    await pump(tester, location: "/more/deadlines");
    spot<DeadlinesScreen>().existsOnce();
    await back(tester);
    expect(tab(tester), 4);
    await back(tester);
    expect(tab(tester), 0);
    expect(closed, isFalse);
  });

  testWidgets("deleting a recipe goes back to the list it was opened from", (tester) async {
    final id = UuidValue.fromString("01900000-0000-7000-8000-000000000001");
    await pump(tester);
    screen<TodayScreen>(tester).onOpenRecipes();
    await settle(tester);
    screen<RecipesScreen>(tester).onOpen(id);
    await settle(tester);
    screen<RecipeScreen>(tester).onEdit();
    await settle(tester);

    screen<RecipeEditScreen>(tester).onDeleted();
    await settle(tester);
    spot<RecipeEditScreen>().doesNotExist();
    spot<RecipeScreen>().doesNotExist();
    spot<RecipesScreen>().existsOnce();
    expect(tab(tester), 0);

    await back(tester);
    spot<TodayScreen>().existsOnce();
  });

  testWidgets("board mode goes back to the settings it was opened from and can open the tabs", (tester) async {
    await pump(tester, location: "/more/settings");
    screen<SettingsScreen>(tester).onOpenBoard();
    await settle(tester);
    spot<BoardScreen>().existsOnce();
    await back(tester);
    spot<SettingsScreen>().existsOnce();

    screen<SettingsScreen>(tester).onOpenBoard();
    await settle(tester);
    screen<BoardScreen>(tester).onOpenShopping();
    await settle(tester);
    spot<BoardScreen>().doesNotExist();
    spot<ShoppingScreen>().existsOnce();
    expect(tester.takeException(), isNull);
  });
}
