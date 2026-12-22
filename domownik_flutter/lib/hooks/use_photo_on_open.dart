import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../core/photo_taker.dart";
import "../models/pending_attachment.dart";
import "../providers/pending_photo_provider.dart";

/// When [enabled], right after the first frame: the photo from the camera button, or, when there is none (the link was
/// opened directly), a new photo of the camera.
void usePhotoOnOpen(WidgetRef ref, {required bool enabled, required ValueChanged<PendingAttachment> onPhoto}) {
  final context = useContext();
  useEffect(() {
    if (!enabled) return null;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final photo = ref.read(pendingPhotoProvider.notifier).take() ?? await ref.read(photoTakerProvider).take();
      if (photo != null && context.mounted) onPhoto(photo);
    });
    return null;
  }, const []);
}
