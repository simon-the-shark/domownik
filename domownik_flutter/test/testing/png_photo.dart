import "dart:ui" as ui;

import "package:domownik/models/pending_attachment.dart";

/// A real one-colour image of the given size. In `testWidgets` call it inside `tester.runAsync`.
Future<PendingAttachment> pngPhoto(int width, int height) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawColor(const ui.Color(0xFF2F8F5B), ui.BlendMode.src);
  final image = await recorder.endRecording().toImage(width, height);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return PendingAttachment(fileName: "photo.png", mimeType: "image/png", bytes: data!.buffer.asUint8List());
}
