import "package:domownik/widgets/app_button.dart";
import "package:domownik/widgets/app_screen.dart";
import "package:domownik/widgets/app_sheet.dart";
import "package:domownik/widgets/app_sheet_body.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../testing/pump_app.dart";

void main() {
  final longForm = Column(children: [for (var i = 0; i < 80; i++) Text("Pole $i")]);

  testWidgets("AppScreen keeps the footer on screen above long content", (tester) async {
    var saved = 0;
    await pumpApp(
      tester,
      AppScreen(
        title: "Nowy wydatek",
        footer: AppButton(label: "Zapisz wydatek", expand: true, onPressed: () => saved++),
        slivers: [SliverToBoxAdapter(child: longForm)],
      ),
    );
    await act.tap(spot<AppButton>().spotText("Zapisz wydatek"));
    expect(saved, 1);
    final screen = tester.getSize(find.byType(AppScreen));
    expect(tester.getBottomLeft(find.byType(AppButton)).dy, lessThanOrEqualTo(screen.height));
  });

  testWidgets("AppSheetBody keeps the footer in the sheet while the form scrolls", (tester) async {
    var saved = 0;
    await pumpApp(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: AppSheet(
          title: "Lek",
          child: AppSheetBody(
            footer: AppButton(label: "Zapisz", expand: true, onPressed: () => saved++),
            child: longForm,
          ),
        ),
      ),
    );
    await act.tap(spot<AppButton>().spotText("Zapisz"));
    expect(saved, 1);
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(tester.getBottomLeft(find.byType(AppButton)).dy, lessThanOrEqualTo(screen.height));
    expect(tester.getTopLeft(find.text("Pole 79")).dy, greaterThan(screen.height));
  });
}
