import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";

import "../config/spacing_config.dart";
import "../i18n/strings.g.dart";
import "../models/household_state.dart";
import "../theme/app_icons.dart";
import "app_chip.dart";

/// Whose a record is: the whole household's (null), mine or another person's.
class MemberPicker extends StatelessWidget {
  const MemberPicker({
    required this.household,
    required this.selected,
    required this.onSelected,
    this.shared,
    super.key,
  });

  final HouseholdState? household;

  /// A member's id, null for the whole household.
  final UuidValue? selected;
  final ValueChanged<UuidValue?> onSelected;

  /// The chip of the whole household; "Wspólne" by default.
  final ({String label, IconData icon})? shared;

  @override
  Widget build(BuildContext context) {
    final shared = this.shared ?? (label: context.t.common.shared, icon: AppIcons.users);
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: [
        AppChip(label: shared.label, icon: shared.icon, selected: selected == null, onTap: () => onSelected(null)),
        for (final member in [?household?.me, ...?household?.others])
          AppChip(label: member.name, selected: selected == member.id, onTap: () => onSelected(member.id)),
      ],
    );
  }
}
