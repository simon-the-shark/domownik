import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:gap/gap.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../config/currency_config.dart";
import "../../../config/spacing_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../theme/app_icons.dart";
import "../../../theme/theme_context.dart";
import "../../../utils/dates.dart";
import "../../../utils/money.dart";
import "../../../widgets/app_button.dart";
import "../../../widgets/app_checkbox.dart";
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_sheet.dart";

/// The currency of the amount and, for a foreign one, whether to convert it to złoty: converted, it shows what it
/// comes to at the NBP rate; kept, what is owed is settled in that currency.
class CurrencyField extends StatelessWidget {
  const CurrencyField({
    required this.currency,
    required this.rate,
    required this.pln,
    required this.convert,
    required this.onChanged,
    required this.onConvert,
    required this.onRetryRate,
    super.key,
  });

  final String currency;

  /// Null for złoty, for a foreign amount kept in its currency and for a saved amount that did not change; loading, the
  /// rate, or an error (offline) otherwise.
  final AsyncValue<ExchangeRate>? rate;

  /// The amount in złoty grosze.
  final int pln;

  /// Whether a foreign amount is converted to złoty.
  final bool convert;
  final ValueChanged<String> onChanged;
  final ValueChanged<bool> onConvert;

  /// Asks for the rate again after it failed.
  final VoidCallback onRetryRate;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.currency;
    final c = context.appColors;
    Future<void> pick() async {
      final picked = await showAppSheet<String>(
        context,
        title: t.title,
        builder: (sheet) => Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final code in [CurrencyConfig.home, ...CurrencyConfig.foreign])
              AppChip(label: code, selected: code == currency, onTap: () => Navigator.of(sheet).pop(code)),
          ],
        ),
      );
      if (picked != null) onChanged(picked);
    }

    final foreign = currency != CurrencyConfig.home;
    final rate = this.rate;
    final (text, color) = switch (rate) {
      null when foreign && convert => (t.saved(amount: formatMoney(pln)), c.inkMuted),
      null when foreign => (t.kept(currency: currency), c.inkMuted),
      null => (null, c.inkMuted),
      AsyncData(:final value) => (
        t.converted(
          amount: formatMoney(pln),
          rate: value.rate.toStringAsFixed(CurrencyConfig.rateDigits).replaceAll(".", ","),
          day: formatDay(readDay(value.effectiveOn)),
        ),
        c.inkMuted,
      ),
      // Also while Riverpod tries again on its own.
      AsyncValue(hasError: true) => (t.offline, c.danger),
      _ => (t.loading, c.inkMuted),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            AppChip(label: currency, icon: AppIcons.coins, selected: foreign, onTap: () => unawaited(pick())),
            if (text != null) ...[
              const Gap(AppSpacing.sm),
              Expanded(
                child: Text(text, style: context.typo.secondary.copyWith(color: color)),
              ),
            ],
          ],
        ),
        if (rate != null && rate.hasError)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: t.retry,
              variant: AppButtonVariant.text,
              size: AppButtonSize.small,
              onPressed: onRetryRate,
            ),
          ),
        if (foreign)
          Row(
            children: [
              AppCheckbox(value: convert, onChanged: onConvert, semanticLabel: t.convert),
              const Gap(AppSpacing.sm),
              Expanded(child: Text(t.convert, style: context.typo.body)),
            ],
          ),
      ],
    );
  }
}
