import "dart:typed_data";

import "package:domownik/core/text_scanner.dart";
import "package:domownik/features/camera/camera.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/models/pending_attachment.dart";
import "package:domownik/models/photo_kind.dart";
import "package:domownik/models/scanned_photo.dart";
import "package:domownik/providers/pending_photo_provider.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:spot/spot.dart";

import "../../testing/fake_household.dart";
import "../../testing/fake_local_ai.dart";
import "../../testing/pump_app.dart";

class _FakeScanner extends TextScanner {
  _FakeScanner(this.text);

  final String text;

  @override
  bool get isSupported => true;

  @override
  Future<ScannedPhoto?> scan(ScanSource source) async =>
      (text: text, file: PendingAttachment(fileName: "photo.jpg", mimeType: "image/jpeg", bytes: Uint8List(1)));
}

void main() {
  Future<(List<PhotoKind>, ProviderContainer)> open(WidgetTester tester, String text, {FakeLocalAi? ai}) async {
    usePhoneSize(tester);
    final kinds = <PhotoKind>[];
    await pumpApp(
      tester,
      CameraScreen(onKind: kinds.add, onCancel: () {}),
      overrides: [
        ...widgetTestOverrides(ai: ai),
        textScannerProvider.overrideWithValue(_FakeScanner(text)),
      ],
    );
    await tester.pump();
    await tester.pump();
    return (kinds, ProviderScope.containerOf(tester.element(find.byType(CameraScreen))));
  }

  testWidgets("a receipt goes straight to the expense form, its text and the photo waiting there", (tester) async {
    final (kinds, container) = await open(tester, "PARAGON FISKALNY\nSUMA PLN 12,00");
    expect(kinds, [PhotoKind.receipt]);
    final photo = container.read(pendingPhotoProvider);
    expect(photo?.text, contains("SUMA PLN"));
    expect(photo?.file.fileName, "photo.jpg");
  });

  testWidgets("when the text doesn't tell, asks what it is", (tester) async {
    final (kinds, _) = await open(tester, "Kot na kanapie");
    expect(kinds, isEmpty);
    spotText(t.camera.question).existsOnce();
    await act.tap(spotText(t.camera.kinds.recipe));
    expect(kinds, [PhotoKind.recipe]);
  });

  testWidgets("when the text doesn't tell, the assistant's guess is marked", (tester) async {
    final ai = FakeLocalAi(ready: true, answer: (_) => {"kind": "recipe"});
    final (kinds, _) = await open(tester, "Kot na kanapie", ai: ai);
    await tester.pumpAndSettle();
    expect(kinds, isEmpty);
    expect(ai.photos.single, isNotNull);
    await act.tap(spotText("${t.camera.kinds.recipe} · ${t.camera.aiGuess}"));
    expect(kinds, [PhotoKind.recipe]);
  });
}
