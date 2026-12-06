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
import "../../../widgets/app_chip.dart";
import "../../../widgets/app_sheet.dart";

/// The currency of the amount and, for a foreign one, what it comes to in złoty at the NBP rate.
class CurrencyField extends StatelessWidget {
  const CurrencyField({
    required this.currency,
    required this.rate,
    required this.pln,
    required this.onChanged,
    super.key,
  });

  final String currency;

  /// Null for złoty; loading, the rate, or an error (offline) otherwise.
  final AsyncValue<ExchangeRate>? rate;

  /// The amount in złoty grosze.
  final int pln;
  final ValueChanged<String> onChanged;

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

    final rate = this.rate;
    final (text, color) = switch (rate) {
      null => (null, c.inkMuted),
      AsyncData(:final value) => (
        t.converted(
          amount: formatMoney(pln),
          rate: value.rate.toStringAsFixed(CurrencyConfig.rateDigits).replaceAll(".", ","),
          day: formatDay(readDay(value.effectiveOn)),
        ),
        c.inkMuted,
      ),
      AsyncError() => (t.offline, c.danger),
      _ => (t.loading, c.inkMuted),
    };
    return Row(
      children: [
        AppChip(
          label: currency,
          icon: AppIcons.coins,
          selected: currency != CurrencyConfig.home,
          onTap: () => unawaited(pick()),
        ),
        if (text != null) ...[
          const Gap(AppSpacing.sm),
          Expanded(
            child: Text(text, style: context.typo.secondary.copyWith(color: color)),
          ),
        ],
      ],
    );
  }
}
