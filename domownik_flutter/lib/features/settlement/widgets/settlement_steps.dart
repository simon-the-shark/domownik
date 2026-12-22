import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/format_ratio.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_card.dart";
import "../../../widgets/app_shapes.dart";
import "../../../widgets/pressable.dart";
import "../utils/settlement_math.dart";

/// The breakdown as a table: a label and one tappable number per person.
class SettlementSteps extends StatelessWidget {
  const SettlementSteps({
    required this.breakdown,
    required this.correctionA,
    required this.household,
    required this.ratioA,
    required this.onShow,
    super.key,
  });

  final MonthBreakdown breakdown;

  /// Late changes of earlier months carried into this one.
  final int correctionA;
  final HouseholdState? household;
  final int ratioA;
  final void Function(String title, List<Expense> expenses) onShow;

  @override
  Widget build(BuildContext context) {
    final t = context.t.settlement;
    final (:a, :b) = household.settlerNames;
    final common = breakdown.categories.isEmpty ? ratioA : breakdown.commonRatioA;
    String signed(int value) => value > 0 ? "+${formatMoney(value)}" : formatMoney(value);

    Widget row(String label, PerPerson? values, {String Function(int)? format, bool strong = false}) {
      final style = strong ? context.typo.bodyStrong : context.typo.body;
      final show = format ?? formatMoney;
      return _TableRow(
        label: label,
        style: style,
        cells: [
          (
            text: show(values?.a ?? 0),
            onTap: values == null ? null : () => onShow(t.expensesOf(label: label, name: a), values.expensesA),
          ),
          (
            text: show(values?.b ?? 0),
            onTap: values == null ? null : () => onShow(t.expensesOf(label: label, name: b), values.expensesB),
          ),
        ],
      );
    }

    final balance = breakdown.balanceA + correctionA;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.steps.title, style: context.typo.section),
          const Gap(AppSpacing.sm),
          _TableRow(label: "", style: context.typo.secondary, cells: [(text: a, onTap: null), (text: b, onTap: null)]),
          row(t.steps.paid, breakdown.paidShared),
          row(common == null ? t.steps.shareMixed : t.steps.share(ratio: formatRatio(common)), breakdown.shareShared),
          _TableRow(
            label: t.steps.difference,
            style: context.typo.body,
            cells: [
              (text: signed(breakdown.differenceA), onTap: null),
              (text: signed(breakdown.differenceB), onTap: null),
            ],
          ),
          row(t.steps.forOther, breakdown.forOther),
          if (correctionA != 0)
            _TableRow(
              label: t.steps.correction,
              style: context.typo.body,
              cells: [(text: signed(correctionA), onTap: null), (text: signed(-correctionA), onTap: null)],
            ),
          _TableRow(
            label: t.steps.balance,
            style: context.typo.bodyStrong,
            cells: [(text: signed(balance), onTap: null), (text: signed(-balance), onTap: null)],
          ),
          const Gap(AppSpacing.sm),
          Text(t.steps.hint(amount: formatMoney(breakdown.sharedTotal)), style: context.typo.secondary),
        ],
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({required this.label, required this.style, required this.cells});

  final String label;
  final TextStyle style;
  final List<({String text, VoidCallback? onTap})> cells;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      children: [
        Expanded(
          flex: _labelFlex,
          child: Text(label, style: style),
        ),
        for (final cell in cells)
          Expanded(
            flex: _cellFlex,
            child: cell.onTap == null
                ? Text(cell.text, style: style, textAlign: TextAlign.end)
                : Pressable(
                    onTap: cell.onTap,
                    shape: AppShapes.rounded(AppRadius.xs),
                    semanticLabel: "$label ${cell.text}",
                    child: Text(
                      cell.text,
                      style: style.copyWith(decoration: TextDecoration.underline),
                      textAlign: TextAlign.end,
                    ),
                  ),
          ),
      ],
    ),
  );
}

const _labelFlex = 4;

const _cellFlex = 3;
