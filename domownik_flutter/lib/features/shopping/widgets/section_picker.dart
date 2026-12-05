import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";

import "../../../config/spacing_config.dart";
import "../../../widgets/app_chip.dart";
import "../utils/section_name.dart";

/// Store sections as chips; one is selected.
class SectionPicker extends StatelessWidget {
  const SectionPicker({required this.selected, required this.onChanged, super.key});

  final ShopSection selected;
  final ValueChanged<ShopSection> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xs,
    children: [
      for (final section in ShopSection.values)
        AppChip(label: sectionName(section), selected: section == selected, onTap: () => onChanged(section)),
    ],
  );
}
