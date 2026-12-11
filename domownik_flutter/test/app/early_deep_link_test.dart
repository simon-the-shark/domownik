import "package:domownik/app/early_deep_link.dart";
import "package:flutter/services.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("a link becomes an app location", () {
    expect(locationOf(Uri.parse("domownik://app/shopping")), "/shopping");
    expect(locationOf(Uri.parse("domownik://app/recipes/new?url=x")), "/recipes/new?url=x");
    expect(locationOf(Uri.parse("/calendar")), "/calendar");
    expect(locationOf(Uri.parse("domownik://app")), "/");
  });

  testWidgets("keeps the link iOS pushes before the router exists", (tester) async {
    final early = EarlyDeepLink();
    // What the iOS engine sends for a cold start from a widget.
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.navigation.name,
      SystemChannels.navigation.codec.encodeMethodCall(
        const MethodCall("pushRouteInformation", {"location": "domownik://app/medicine", "state": null}),
      ),
      (_) {},
    );
    expect(early.take(), "/medicine");
  });

  testWidgets("nothing pushed, nothing taken", (tester) async {
    expect(EarlyDeepLink().take(), isNull);
  });
}
