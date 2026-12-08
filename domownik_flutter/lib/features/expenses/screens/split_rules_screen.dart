import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/household_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../providers/category_ratios_provider.dart";
import "../../../providers/household_provider.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/category_ratio.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/format_ratio.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_icon_button.dart";
import "../../../widgets/app_screen.dart";
import "../../../widgets/app_sheet.dart";
import "../../../widgets/undo_snackbar.dart";
import "../api/expenses_writer.dart";
import "../api/split_schemes_provider.dart";
import "../utils/scheme_summary.dart";
import "../widgets/category_ratio_sheet.dart";
import "../widgets/money_row.dart";
import "../widgets/ratio_stepper.dart";

/// How shared expenses are split: the household ratio, exceptions per category (rent 50/50) and saved schemes.
class SplitRulesScreen extends ConsumerWidget {
  const SplitRulesScreen({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.t.expenses.ratios;
    final household = ref.watch(householdStateProvider).value;
    final exceptions = ref.watch(categoryRatiosProvider).value ?? const IMapConst<ExpenseCategory, int>({});
    final schemes = ref.watch(splitSchemesProvider).value ?? const IListConst<SplitScheme>([]);
    final writer = ref.watch(expensesWriterProvider.notifier);
    final householdRatioA = household?.ratioA ?? HouseholdConfig.defaultRatioA;
    final nameA = household?.memberBySlot(MemberSlot.a)?.name ?? "A";
    final nameB = household?.memberBySlot(MemberSlot.b)?.name ?? "B";

    void setHousehold(int ratioA) => unawaited(ref.read(householdActionsProvider.notifier).updateRatio(ratioA));

    Future<void> setCategory(ExpenseCategory category, int? ratioA) async {
      final before = await writer.setCategoryRatio(category, ratioA);
      if (!context.mounted) return;
      showUndoSnackbar(
        context,
        message: t.categorySaved(category: expenseCategoryName(category)),
        onUndo: () => unawaited(writer.restoreCategoryRatio(category, before)),
      );
    }

    void openCategory(ExpenseCategory category) => unawaited(
      showAppSheet<void>(
        context,
        title: expenseCategoryName(category),
        builder: (_) => CategoryRatioSheet(
          exception: exceptions[category],
          householdRatioA: householdRatioA,
          nameA: nameA,
          nameB: nameB,
          onSave: (ratioA) => unawaited(setCategory(category, ratioA)),
        ),
      ),
    );

    void openScheme(SplitScheme scheme) => unawaited(
      showAppSheet<void>(
        context,
        title: scheme.name,
        builder: (sheet) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_summary(scheme, household), style: sheet.typo.secondary),
            const Gap(AppSpacing.lg),
            AppButton(
              label: sheet.t.common.delete,
              icon: AppIcons.trash,
              variant: AppButtonVariant.outlined,
              expand: true,
              onPressed: () {
                Navigator.of(sheet).pop();
                unawaited(writer.deleteScheme(scheme));
                showUndoSnackbar(
                  context,
                  message: context.t.common.deleted(name: scheme.name),
                  onUndo: () => unawaited(writer.restoreScheme(scheme)),
                );
              },
            ),
          ],
        ),
      ),
    );

    return AppScreen(
      title: t.title,
      subtitle: t.subtitle,
      leading: AppIconButton(icon: AppIcons.caretLeft, tooltip: context.t.common.back, onPressed: onBack),
      slivers: [
        SliverToBoxAdapter(
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.householdTitle, style: context.typo.section),
                const Gap(AppSpacing.sm),
                RatioStepper(ratioA: householdRatioA, nameA: nameA, nameB: nameB, onChanged: setHousehold),
                const Gap(AppSpacing.xs),
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: [
                    for (final preset in HouseholdConfig.ratioPresets)
                      AppChip(
                        label: formatRatio(preset),
                        selected: preset == householdRatioA,
                        onTap: () => setHousehold(preset),
                      ),
                  ],
                ),
                const Gap(AppSpacing.sm),
                Text(t.newOnly, style: context.typo.secondary),
              ],
            ),
          ),
        ),
        const SliverGap(AppSpacing.md),
        SliverToBoxAdapter(
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.categoriesTitle, style: context.typo.section),
                Text(t.categoriesHint, style: context.typo.secondary),
                const Gap(AppSpacing.sm),
                for (final category in ExpenseCategory.values)
                  MoneyRow(
                    icon: expenseCategoryIcon(category),
                    title: expenseCategoryName(category),
                    detail: exceptions.containsKey(category) ? t.exception : t.likeHouseholdShort,
                    amount: formatRatio(ratioFor(category, exceptions, householdRatioA)),
                    muted: !exceptions.containsKey(category),
                    onTap: () => openCategory(category),
                  ),
              ],
            ),
          ),
        ),
        const SliverGap(AppSpacing.md),
        SliverToBoxAdapter(
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.schemesTitle, style: context.typo.section),
                const Gap(AppSpacing.xs),
                if (schemes.isEmpty)
                  Text(t.schemesEmpty, style: context.typo.secondary)
                else
                  for (final scheme in schemes)
                    MoneyRow(
                      icon: AppIcons.star,
                      title: scheme.name,
                      detail: _summary(scheme, household),
                      amount: "",
                      onTap: () => openScheme(scheme),
                    ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  static String _summary(SplitScheme scheme, HouseholdState? household) => schemeSummary(
    store: scheme.store,
    split: scheme.split,
    customRatioA: scheme.customRatioA,
    category: scheme.category,
    household: household,
  );
}
