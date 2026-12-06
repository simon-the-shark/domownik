import "package:domownik/core/text_scanner.dart";
import "package:domownik/features/camera/camera.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/models/photo_kind.dart";
import "package:domownik/providers/pending_photo_provider.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:spot/spot.dart";

import "../../testing/fake_household.dart";
import "../../testing/pump_app.dart";

class _FakeScanner extends TextScanner {
  _FakeScanner(this.text);

  final String text;

  @override
  bool get isSupported => true;

  @override
  Future<String?> scan(ScanSource source) async => text;
}

void main() {
  Future<(List<PhotoKind>, ProviderContainer)> open(WidgetTester tester, String text) async {
    usePhoneSize(tester);
    final kinds = <PhotoKind>[];
    await pumpApp(
      tester,
      CameraScreen(onKind: kinds.add, onCancel: () {}),
      overrides: [...widgetTestOverrides(), textScannerProvider.overrideWithValue(_FakeScanner(text))],
    );
    await tester.pump();
    await tester.pump();
    return (kinds, ProviderScope.containerOf(tester.element(find.byType(CameraScreen))));
  }

  testWidgets("a receipt goes straight to the expense form, its text waiting there", (tester) async {
    final (kinds, container) = await open(tester, "PARAGON FISKALNY\nSUMA PLN 12,00");
    expect(kinds, [PhotoKind.receipt]);
    expect(container.read(pendingPhotoProvider), contains("SUMA PLN"));
  });

  testWidgets("when the text doesn't tell, asks what it is", (tester) async {
    final (kinds, _) = await open(tester, "Kot na kanapie");
    expect(kinds, isEmpty);
    spotText(t.camera.question).existsOnce();
    await act.tap(spotText(t.camera.kinds.recipe));
    expect(kinds, [PhotoKind.recipe]);
  });
}
