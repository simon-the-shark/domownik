import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../core/text_scanner.dart";
import "../providers/pending_photo_provider.dart";

/// When [enabled], right after the first frame: the text of the photo from the camera button, or, when there is
/// none (the link was opened directly), a new photo of the camera. [onText] gets the text.
void usePhotoOnOpen(WidgetRef ref, {required bool enabled, required ValueChanged<String> onText}) {
  final context = useContext();
  useEffect(() {
    if (!enabled) return null;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final scanner = ref.read(textScannerProvider);
      final text =
          ref.read(pendingPhotoProvider.notifier).take() ??
          (scanner.isSupported ? await scanner.scan(ScanSource.camera) : null);
      if (text != null && context.mounted) onText(text);
    });
    return null;
  }, const []);
}
