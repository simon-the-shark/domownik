import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/empty_state.dart";
import "../../../widgets/section_label.dart";
import "../utils/medicine_rules.dart";
import "medicine_row.dart";

/// The other medicines matching the search: the expired ones first, then by expiry date.
class MedicinesSection extends StatelessWidget {
  const MedicinesSection({
    required this.items,
    required this.query,
    required this.household,
    required this.onOpen,
    required this.onUse,
    required this.onRunningOut,
    required this.onReview,
    super.key,
  });

  final IList<Medicine> items;
  final String query;
  final HouseholdState? household;
  final ValueChanged<Medicine?> onOpen;
  final ValueChanged<Medicine> onUse;
  final ValueChanged<Medicine> onRunningOut;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) => SliverMainAxisGroup(slivers: _slivers(context));

  List<Widget> _slivers(BuildContext context) {
    final t = context.t.medicine;
    final all = items.where((item) => item.kind == MedicineKind.medicine).toList();
    if (all.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: EmptyState(
            message: t.medicines.empty,
            icon: AppIcons.pill,
            actionLabel: t.add,
            onAction: () => onOpen(null),
          ),
        ),
      ];
    }
    final found = all.where((item) => matchesMedicine(item, query)).toList();
    if (found.isEmpty) {
      return [
        SliverToBoxAdapter(
          child: EmptyState(message: t.medicines.noResults, icon: AppIcons.magnifyingGlass),
        ),
      ];
    }
    final expired = found.where((item) => expiryState(item.expiresOn) == ExpiryState.expired).toList();
    final valid = found.where((item) => expiryState(item.expiresOn) != ExpiryState.expired).toList()
      ..sort((a, b) => (a.expiresOn ?? _never).compareTo(b.expiresOn ?? _never));

    List<Widget> group(String title, List<Medicine> rows, {String? hint}) => [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionLabel(title),
              if (hint != null) Text(hint, style: context.typo.secondary),
            ],
          ),
        ),
      ),
      SliverList.list(
        children: [
          for (final medicine in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: MedicineRow(
                medicine: medicine,
                household: household,
                onTap: () => onOpen(medicine),
                onUse: () => onUse(medicine),
                onRunningOut: () => onRunningOut(medicine),
              ),
            ),
        ],
      ),
      const SliverGap(AppSpacing.md),
    ];

    return [
      if (expired.isNotEmpty) ...group(t.medicines.expiredTitle, expired, hint: t.medicines.expiredHint),
      if (query.isEmpty)
        SliverToBoxAdapter(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: t.review.button,
              icon: AppIcons.checkCircle,
              variant: AppButtonVariant.soft,
              onPressed: onReview,
            ),
          ),
        ),
      if (query.isEmpty) const SliverGap(AppSpacing.md),
      if (valid.isNotEmpty) ...group(t.medicines.validTitle, valid),
    ];
  }
}

/// Sorts medicines without an expiry date last.
final _never = DateTime.utc(9999);
