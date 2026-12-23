import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../utils/whole_number_validator.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../models/medicine_form.dart";
import "../utils/pack_pieces.dart";

/// What a package holds, how many pieces there are (and how long one is worn, for a [diabetes] supply), and a chip
/// that adds another package.
class MedicineStockFields extends StatelessWidget {
  const MedicineStockFields({required this.form, required this.diabetes, super.key});

  final MedicineFormForm form;
  final bool diabetes;

  @override
  Widget build(BuildContext context) {
    final t = context.t.medicine.sheet;
    Widget count(FormControl<String> control, String label, String hint) => Expanded(
      child: ReactiveAppTextField<String>(
        formControl: control,
        label: label,
        hint: hint,
        keyboardType: TextInputType.number,
        validationMessages: {WholeNumberValidator.key: (_) => t.countError},
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReactiveAppTextField<String>(formControl: form.quantityControl, label: t.quantityLabel, hint: t.quantityHint),
        const Gap(AppSpacing.md),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            count(form.stockControl, diabetes ? t.stockLabel : t.piecesLabel, t.stockHint),
            if (diabetes) ...[const Gap(AppSpacing.sm), count(form.wearDaysControl, t.wearDaysLabel, t.wearDaysHint)],
          ],
        ),
        ReactiveValueListenableBuilder<String>(
          formControl: form.quantityControl,
          builder: (_, quantity, _) => switch (packPieces(quantity.value)) {
            final pieces? => _AddPackChip(pieces: pieces, stock: form.stockControl),
            null => const SizedBox.shrink(),
          },
        ),
      ],
    );
  }
}

class _AddPackChip extends StatelessWidget {
  const _AddPackChip({required this.pieces, required this.stock});

  final int pieces;
  final FormControl<String> stock;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpacing.xs),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: AppChip(
        label: context.t.medicine.sheet.addPack(n: pieces),
        icon: AppIcons.plus,
        selected: false,
        onTap: () => stock.value = "${(parseWholeNumber(stock.value ?? "") ?? 0) + pieces}",
      ),
    ),
  );
}
