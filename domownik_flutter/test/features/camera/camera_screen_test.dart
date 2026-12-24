import "dart:async";

import "package:domownik/core/photo_taker.dart";
import "package:domownik/features/camera/camera.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/models/pending_attachment.dart";
import "package:domownik/providers/pending_photo_provider.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:spot/spot.dart";

import "../../testing/fake_assistant.dart";
import "../../testing/fake_household.dart";
import "../../testing/pump_app.dart";

void main() {
  Future<(List<PhotoKind>, ProviderContainer)> open(WidgetTester tester, {FakeAssistant? assistant}) async {
    usePhoneSize(tester);
    final kinds = <PhotoKind>[];
    await pumpApp(
      tester,
      CameraScreen(onKind: kinds.add, onCancel: () {}),
      overrides: [
        ...widgetTestOverrides(assistant: assistant),
        photoTakerProvider.overrideWithValue(FakePhotoTaker()),
      ],
    );
    await tester.pumpAndSettle();
    return (kinds, ProviderScope.containerOf(tester.element(find.byType(CameraScreen))));
  }

  testWidgets("a receipt goes straight to the expense form, the photo waiting there", (tester) async {
    final assistant = FakeAssistant(() => PhotoKind.receipt);
    final (kinds, container) = await open(tester, assistant: assistant);
    expect(kinds, [PhotoKind.receipt]);
    expect(assistant.photos.single.fileName, "photo.jpg");
    expect(container.read(pendingPhotoProvider)?.fileName, "photo.jpg");
  });

  testWidgets("the person can pick without waiting; the late answer changes nothing", (tester) async {
    final answer = Completer<PhotoKind?>();
    final (kinds, _) = await open(tester, assistant: FakeAssistant(() => answer.future));
    spotText(t.camera.guessing).existsOnce();
    await act.tap(spotText(t.camera.kinds.recipe));
    answer.complete(PhotoKind.receipt);
    await tester.pumpAndSettle();
    expect(kinds, [PhotoKind.recipe]);
  });

  testWidgets("asks what it is when the assistant doesn't know, fails or is off", (tester) async {
    for (final assistant in [FakeAssistant(() => null), FakeAssistant(() => throw Exception("offline")), null]) {
      final (kinds, _) = await open(tester, assistant: assistant);
      expect(kinds, isEmpty);
      spotText(t.camera.question).existsOnce();
      spotText(t.camera.guessing).doesNotExist();
      await act.tap(spotText(t.camera.kinds.document));
      expect(kinds, [PhotoKind.document]);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets("giving up on another photo keeps the first one", (tester) async {
    usePhoneSize(tester);
    final kinds = <PhotoKind>[];
    var cancelled = false;
    final camera = _CameraOnce();
    await pumpApp(
      tester,
      CameraScreen(onKind: kinds.add, onCancel: () => cancelled = true),
      overrides: [...widgetTestOverrides(), photoTakerProvider.overrideWithValue(camera)],
    );
    await tester.pumpAndSettle();
    await act.tap(spotText(t.camera.again));
    await tester.pumpAndSettle();
    expect(camera.asked, 2);
    expect(cancelled, isFalse);
    await act.tap(spotText(t.camera.kinds.receipt));
    expect(kinds, [PhotoKind.receipt]);
    final container = ProviderScope.containerOf(tester.element(find.byType(CameraScreen)));
    expect(container.read(pendingPhotoProvider)?.fileName, "photo.jpg");
  });
}

/// Gives a photo the first time; then the person closes the camera.
class _CameraOnce extends FakePhotoTaker {
  var asked = 0;

  @override
  Future<PendingAttachment?> take({double maxSide = 0}) async =>
      asked++ == 0 ? await super.take(maxSide: maxSide) : null;
}
