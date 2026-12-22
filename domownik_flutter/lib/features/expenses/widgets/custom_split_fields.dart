import "package:flutter/services.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/expense_split.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/reactive_app_text_field.dart";
import "../models/expense_form.dart";
import "ratio_stepper.dart";

/// "Inaczej": person A's share in percent, or an amount typed for each person. One amount is enough, the other person
/// takes the rest.
class CustomSplitFields extends StatelessWidget {
  const CustomSplitFields({
    required this.byAmounts,
    required this.onByAmounts,
    required this.ratioA,
    required this.onRatioA,
    required this.nameA,
    required this.nameB,
    required this.shareA,
    required this.shareB,
    required this.amount,
    required this.excess,
    required this.shares,
    required this.currency,
    super.key,
  });

  final bool byAmounts;
  final ValueChanged<bool> onByAmounts;

  /// Basis points.
  final int ratioA;
  final ValueChanged<int> onRatioA;
  final String nameA;
  final String nameB;
  final FormControl<String> shareA;
  final FormControl<String> shareB;

  /// The whole expense in [currency].
  final int amount;

  /// How much the typed amounts are over [amount]; 0 when they fit.
  final int excess;

  /// The split the typed amounts give; null while they give none.
  final Shares? shares;

  /// The currency the amounts are typed in.
  final String currency;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.edit;
    final shares = this.shares;
    final rest = shares == null ? 0 : amount - shares.a - shares.b;
    final money = [excess, rest].map((value) => formatMoney(value, currency: currency)).toList();
    final (note, wrong) = switch (shares) {
      _ when excess > 0 => (t.amountsTooMuch(amount: money.first), true),
      null => (t.amountsHint, false),
      _ when rest > 0 => (t.amountsRest(amount: money.last), false),
      _ => (null, false),
    };
    Widget field(FormControl<String> control, String name, int? share) => Expanded(
      child: ReactiveAppTextField<String>(
        formControl: control,
        label: t.amountFor(name: name),
        // Left empty, the person takes the rest.
        hint: share == null || amount == 0 ? null : formatMoneyInput(share),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        textInputAction: TextInputAction.next,
        validationMessages: {AmountValidator.key: (_) => context.t.common.validation.amount},
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            AppChip(label: t.splitByPercent, selected: !byAmounts, onTap: () => onByAmounts(false)),
            AppChip(label: t.splitByAmounts, selected: byAmounts, onTap: () => onByAmounts(true)),
          ],
        ),
        const Gap(AppSpacing.sm),
        if (!byAmounts)
          RatioStepper(ratioA: ratioA, nameA: nameA, nameB: nameB, onChanged: onRatioA)
        else ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [field(shareA, nameA, shares?.a), const Gap(AppSpacing.sm), field(shareB, nameB, shares?.b)],
          ),
          if (note != null) ...[
            const Gap(AppSpacing.xs),
            Text(note, style: context.typo.secondary.copyWith(color: wrong ? context.appColors.danger : null)),
          ],
        ],
      ],
    );
  }
}
