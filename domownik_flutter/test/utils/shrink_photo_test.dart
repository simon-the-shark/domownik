import "dart:typed_data";
import "dart:ui" as ui;

import "package:domownik/models/pending_attachment.dart";
import "package:domownik/utils/shrink_photo.dart";
import "package:flutter_test/flutter_test.dart";

import "../testing/png_photo.dart";

Future<(int, int)> _sizeOf(Uint8List bytes) async {
  final image = (await (await ui.instantiateImageCodec(bytes)).getNextFrame()).image;
  return (image.width, image.height);
}

void main() {
  test("scales the longer side down and keeps the proportions", () async {
    final wide = await shrinkPhoto(await pngPhoto(800, 400), maxSide: 200);
    expect(await _sizeOf(wide!.bytes), (200, 100));
    final tall = await shrinkPhoto(await pngPhoto(300, 900), maxSide: 300);
    expect(await _sizeOf(tall!.bytes), (100, 300));
  });

  test("leaves a small photo as it is", () async {
    final photo = await pngPhoto(100, 80);
    expect(await shrinkPhoto(photo, maxSide: 200), same(photo));
  });

  test("null for something that is not an image", () async {
    final file = PendingAttachment(fileName: "a.jpg", mimeType: "image/jpeg", bytes: Uint8List(20));
    expect(await shrinkPhoto(file, maxSide: 200), isNull);
  });
}
