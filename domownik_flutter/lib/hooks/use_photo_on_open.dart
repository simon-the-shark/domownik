import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../core/text_scanner.dart";
import "../models/scanned_photo.dart";
import "../providers/pending_photo_provider.dart";

/// When [enabled], right after the first frame: the photo from the camera button, or, when there is none (the link was
/// opened directly), a new photo of the camera. [onPhoto] gets its text and the file to attach.
void usePhotoOnOpen(WidgetRef ref, {required bool enabled, required ValueChanged<ScannedPhoto> onPhoto}) {
  final context = useContext();
  useEffect(() {
    if (!enabled) return null;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final scanner = ref.read(textScannerProvider);
      final photo =
          ref.read(pendingPhotoProvider.notifier).take() ??
          (scanner.isSupported ? await scanner.scan(ScanSource.camera) : null);
      if (photo != null && context.mounted) onPhoto(photo);
    });
    return null;
  }, const []);
}
