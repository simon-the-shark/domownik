import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";

import "../../../config/medicine_config.dart";
import "../../../config/spacing_config.dart";
import "../../../core/barcode_scanner.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_sheet.dart";
import "../utils/pack_code.dart";

/// The camera reading the barcode of a medicine box; closes with the first code that names a package ([PackCode]).
class BarcodeSheet extends HookWidget {
  const BarcodeSheet({super.key});

  /// Opens the camera; the read code, or null when closed.
  static Future<PackCode?> show(BuildContext context) =>
      showAppSheet<PackCode>(context, title: context.t.medicine.barcode.title, builder: (_) => const BarcodeSheet());

  @override
  Widget build(BuildContext context) {
    final t = context.t.medicine.barcode;
    final done = useRef(false);
    final notMedicine = useState(false);

    void read(String raw) {
      if (done.value) return;
      final code = parsePackCode(raw);
      if (code == null) {
        notMedicine.value = true;
        return;
      }
      done.value = true;
      Navigator.of(context).pop(code);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: ColoredBox(
            color: context.appColors.surfaceSunk,
            child: SizedBox(
              height: MedicineConfig.scannerHeight,
              child: BarcodeCamera(
                onCode: read,
                unavailable: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text(t.unavailable, style: context.typo.secondary, textAlign: TextAlign.center),
                  ),
                ),
              ),
            ),
          ),
        ),
        const Gap(AppSpacing.md),
        Text(notMedicine.value ? t.notMedicine : t.hint, style: context.typo.secondary),
      ],
    );
  }
}
