import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/format_ratio.dart";
import "../../../utils/money.dart";
import "../../../widgets/amount_text.dart";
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

    Widget row(String label, PerPerson values, {String Function(int)? format, bool strong = false}) {
      final style = strong ? context.typo.bodyStrong : context.typo.body;
      final show = format ?? formatMoney;
      return _TableRow(
        label: label,
        style: style,
        cells: [
          (text: show(values.a), onTap: () => onShow(t.expensesOf(label: label, name: a), values.expensesA)),
          (text: show(values.b), onTap: () => onShow(t.expensesOf(label: label, name: b), values.expensesB)),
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
              (text: signedMoney(breakdown.differenceA), onTap: null),
              (text: signedMoney(breakdown.differenceB), onTap: null),
            ],
          ),
          row(t.steps.forOther, breakdown.forOther),
          if (correctionA != 0)
            _TableRow(
              label: t.steps.correction,
              style: context.typo.body,
              cells: [(text: signedMoney(correctionA), onTap: null), (text: signedMoney(-correctionA), onTap: null)],
            ),
          _TableRow(
            label: t.steps.balance,
            style: context.typo.bodyStrong,
            cells: [(text: signedMoney(balance), onTap: null), (text: signedMoney(-balance), onTap: null)],
          ),
          const Gap(AppSpacing.sm),
          Text(t.steps.hint(amount: formatMoney(breakdown.sharedTotal)), style: context.typo.secondary),
        ],
      ),
    );
  }
}

/// The label with a number per person beside it, or below it when there is no room for both. A number never breaks: it
/// gets smaller instead.
class _TableRow extends StatelessWidget {
  const _TableRow({required this.label, required this.style, required this.cells});

  final String label;
  final TextStyle style;
  final List<({String text, VoidCallback? onTap})> cells;

  @override
  Widget build(BuildContext context) {
    Widget cell(({String text, VoidCallback? onTap}) cell) {
      final onTap = cell.onTap;
      final text = AmountText(
        cell.text,
        style: onTap == null ? style : style.copyWith(decoration: TextDecoration.underline),
        alignment: AlignmentDirectional.centerEnd,
      );
      if (onTap == null) return Align(alignment: AlignmentDirectional.centerEnd, child: text);
      return Pressable(
        onTap: onTap,
        shape: AppShapes.rounded(AppRadius.xs),
        semanticLabel: "$label ${cell.text}",
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.tap),
          child: Align(alignment: AlignmentDirectional.centerEnd, heightFactor: 1, child: text),
        ),
      );
    }

    final values = [
      for (final item in cells) ...[const Gap(AppSpacing.sm), Expanded(flex: _cellFlex, child: cell(item))],
    ];
    final text = Text(label, style: style);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: LayoutBuilder(
        builder: (context, constraints) =>
            constraints.maxWidth < MediaQuery.textScalerOf(context).scale(AppSizes.personTableMin)
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (label.isNotEmpty) text,
                  Row(children: values),
                ],
              )
            : Row(
                children: [
                  Expanded(flex: _labelFlex, child: text),
                  ...values,
                ],
              ),
      ),
    );
  }
}

const _labelFlex = 4;

const _cellFlex = 3;
