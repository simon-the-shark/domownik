import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_checkbox.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/app_sheet_body.dart";
import "../../../widgets/pressable.dart";
import "../../../widgets/section_label.dart";
import "../utils/packing.dart";

/// Which medicines to take on the trip: mine and the shared ones, none ticked at first. [confirmLabel] closes it with the ticked ones
/// (maybe none), or with null when dismissed.
class PickMedicinesSheet extends HookWidget {
  const PickMedicinesSheet({
    required this.own,
    required this.shared,
    required this.tripEnd,
    required this.confirmLabel,
    super.key,
  });

  final List<Medicine> own;
  final List<Medicine> shared;

  /// The last day of the trip: a medicine that expires earlier says so.
  final DateTime tripEnd;
  final String confirmLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.t.trips.pickMedicines;
    final picked = useState(const <UuidValue>{});

    void toggle(UuidValue id) =>
        picked.value = picked.value.contains(id) ? ({...picked.value}..remove(id)) : {...picked.value, id};

    return AppSheetBody(
      footer: AppButton(
        label: confirmLabel,
        expand: true,
        onPressed: () => Navigator.of(context).pop([
          for (final medicine in [...own, ...shared])
            if (picked.value.contains(medicine.id)) medicine,
        ]),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(t.hint, style: context.typo.secondary),
          const Gap(AppSpacing.md),
          for (final (label, medicines) in [(t.own, own), (t.shared, shared)])
            if (medicines.isNotEmpty) ...[
              SectionLabel(label),
              for (final medicine in medicines)
                _MedicineChoice(
                  medicine: medicine,
                  expiresOn: expiryBefore(medicine, tripEnd),
                  picked: picked.value.contains(medicine.id),
                  onToggle: () => toggle(medicine.id!),
                ),
              const Gap(AppSpacing.md),
            ],
        ],
      ),
    );
  }
}

class _MedicineChoice extends StatelessWidget {
  const _MedicineChoice({
    required this.medicine,
    required this.expiresOn,
    required this.picked,
    required this.onToggle,
  });

  final Medicine medicine;

  /// Set when it expires before the trip is over.
  final DateTime? expiresOn;
  final bool picked;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.appColors;
    final title = medicineTitle(medicine);
    final detail = [?medicine.substance, ?medicine.location].join(" · ");
    return Pressable(
      onTap: onToggle,
      shape: AppShapes.rounded(AppRadius.sm),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSizes.row),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
          child: Row(
            children: [
              AppCheckbox(value: picked, onChanged: (_) => onToggle(), semanticLabel: title),
              const Gap(AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.typo.body),
                    if (detail.isNotEmpty) Text(detail, style: context.typo.caption.copyWith(color: c.inkMuted)),
                    if (expiresOn case final day?)
                      Text(
                        context.t.trips.warnings.expires(day: formatDay(day)),
                        style: context.typo.caption.copyWith(color: c.warning),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
