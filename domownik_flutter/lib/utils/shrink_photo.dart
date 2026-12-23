import "dart:ui" as ui;

import "../models/pending_attachment.dart";

/// [photo] with its longer side at most [maxSide] pixels. The pickers scale photos on phones only, so a photo chosen on
/// a computer or in a browser may still be a full-size one. Null when it is not an image this device can read.
Future<PendingAttachment?> shrinkPhoto(PendingAttachment photo, {required double maxSide}) async {
  var fits = true;
  try {
    final codec = await ui.instantiateImageCodecWithSize(
      await ui.ImmutableBuffer.fromUint8List(photo.bytes),
      getTargetSize: (width, height) {
        final longer = width > height ? width : height;
        if (longer <= maxSide) return const ui.TargetImageSize();
        fits = false;
        // The other side follows, so the proportions stay.
        return width > height
            ? ui.TargetImageSize(width: maxSide.round())
            : ui.TargetImageSize(height: maxSide.round());
      },
    );
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    final data = fits ? null : await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (data == null) return fits ? photo : null;
    return PendingAttachment(fileName: "photo.png", mimeType: "image/png", bytes: data.buffer.asUint8List());
  } on Exception {
    return null;
  }
}
