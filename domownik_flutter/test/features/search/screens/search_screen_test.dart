import "package:domownik/config/search_config.dart";
import "package:domownik/features/search/api/search_results_provider.dart";
import "package:domownik/features/search/search.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../../../testing/fake_household.dart";
import "../../../testing/pump_app.dart";

void main() {
  testWidgets("asks for two letters, then shows results by kind and opens one", (tester) async {
    usePhoneSize(tester);
    final opened = <SearchHit>[];
    const hit = (
      kind: SearchKind.expense,
      id: "e1",
      title: "Zakupy",
      extra: "Biedronka",
      day: null,
      amount: null,
      done: false,
    );
    await pumpApp(
      tester,
      SearchScreen(onBack: () {}, onOpen: opened.add),
      overrides: [
        ...widgetTestOverrides(),
        searchResultsProvider("bie").overrideWith((ref) => IList(const [hit])),
      ],
    );
    spotText(t.search.start).existsOnce();

    await tester.enterText(find.byType(EditableText), "bie");
    await tester.pump();
    await tester.pump(SearchConfig.debounce * 2);
    await tester.pump();
    await tester.pump();
    spotText(t.search.kinds.expenses).existsOnce();
    await tester.tap(find.text("Zakupy"));
    expect(opened, [hit]);
  });
}
