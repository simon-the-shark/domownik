import "package:flutter/widgets.dart";
import "package:gap/gap.dart";

import "../../../config/spacing_config.dart";
import "../../../theme/theme_context.dart";

class AmountRow extends StatelessWidget {
  const AmountRow({required this.label, required this.amount, this.detail = "", this.strong = false, super.key});

  final String label;
  final String amount;
  final String detail;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? context.typo.bodyStrong : context.typo.body;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: style),
                if (detail.isNotEmpty) Text(detail, style: context.typo.caption),
              ],
            ),
          ),
          const Gap(AppSpacing.md),
          Text(amount, style: style),
        ],
      ),
    );
  }
}
