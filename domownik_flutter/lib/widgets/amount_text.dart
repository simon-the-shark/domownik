import "package:flutter/widgets.dart";

/// An amount in one line: with a big system font it gets smaller instead of breaking inside the number.
class AmountText extends StatelessWidget {
  const AmountText(this.text, {required this.style, this.alignment = AlignmentDirectional.centerStart, super.key});

  /// Already formatted ("86,47 zł").
  final String text;
  final TextStyle style;

  /// Where a smaller amount stays within its room.
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: alignment,
    child: Text(text, style: style, maxLines: 1, softWrap: false),
  );
}
