import "package:domownik/theme/theme_context.dart";
import "package:domownik/widgets/amount_text.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: AmountText)
Widget buildAmountTextUseCase(BuildContext context) => Center(
  child: SizedBox(
    width: context.knobs.double.slider(label: "width", initialValue: 200, min: 60, max: 400),
    child: AmountText(
      context.knobs.string(label: "text", initialValue: "49 256,96 zł"),
      style: context.typo.amount,
      alignment: context.knobs.object.dropdown(
        label: "alignment",
        options: const [AlignmentDirectional.centerStart, AlignmentDirectional.centerEnd],
      ),
    ),
  ),
);
