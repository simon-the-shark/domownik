import "dart:async";

import "package:flutter/foundation.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:mobile_scanner/mobile_scanner.dart";

/// Whether the camera can read barcodes here: Android, iOS and the web.
bool get barcodeScannerSupported =>
    kIsWeb || defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS;

/// A live camera view reading the barcodes on a medicine box: the EAN-13 and the square GS1 DataMatrix (code, expiry
/// date, batch). Each read code goes to [onCode] as its raw text; the reading happens on the phone. The only place
/// that uses `mobile_scanner`.
class BarcodeCamera extends HookWidget {
  const BarcodeCamera({required this.onCode, required this.unavailable, super.key});

  final ValueChanged<String> onCode;

  /// Shown instead of the camera when it cannot start (no permission, no camera).
  final Widget unavailable;

  @override
  Widget build(BuildContext context) {
    final controller = useMemoized(
      () => MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        formats: const [BarcodeFormat.ean13, BarcodeFormat.ean8, BarcodeFormat.dataMatrix],
      ),
    );
    useEffect(
      () =>
          () => unawaited(controller.dispose()),
      [controller],
    );
    return MobileScanner(
      controller: controller,
      onDetect: (capture) {
        for (final barcode in capture.barcodes) {
          if (barcode.rawValue case final raw? when raw.isNotEmpty) onCode(raw);
        }
      },
      errorBuilder: (_, _) => unavailable,
    );
  }
}
