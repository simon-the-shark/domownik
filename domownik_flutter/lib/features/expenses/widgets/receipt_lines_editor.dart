import "dart:async";

import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";

import "../../../i18n/strings.g.dart";
import "../../../widgets/app_sheet.dart";
import "../models/receipt_line.dart";
import "../utils/store_hints.dart";
import "line_sheet.dart";
import "receipt_lines.dart";

/// [ReceiptLines] that can be added, changed and removed in a sheet.
class ReceiptLinesEditor extends StatelessWidget {
  const ReceiptLinesEditor({
    required this.lines,
    required this.rules,
    required this.amount,
    required this.ratioA,
    required this.nameA,
    required this.nameB,
    required this.onChanged,
    super.key,
  });

  final IList<ReceiptLine> lines;

  /// The store's saved rules for splitting lines (see `ruleSplit`).
  final String? rules;

  /// The whole receipt, grosze.
  final int amount;

  /// Person A's share of the shared part.
  final int ratioA;
  final String nameA;

  /// Null while there is nobody to split with.
  final String? nameB;

  /// Gets a change to make to the lines there are then: they can change while the sheet is open.
  final void Function(IList<ReceiptLine> Function(IList<ReceiptLine> lines) change) onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.t.expenses.lines;

    Future<void> open(int? index) async {
      final current = index == null ? null : lines[index];
      final result = await showAppSheet<LineSheetResult>(
        context,
        title: current == null ? t.newTitle : current.name,
        builder: (_) => LineSheet(
          initial: current == null ? null : (name: current.name, amount: current.amount, discount: current.discount),
        ),
      );
      if (result == null || (index == null && result.removed)) return;
      final line = (
        name: result.name,
        amount: result.price - result.discount,
        discount: result.discount,
        split: current?.split ?? ruleSplit(result.name, rules) ?? SplitKind.household,
      );
      onChanged((lines) {
        if (index == null || current == null) return lines.add(line);
        // A photo read meanwhile may have moved the line or replaced them all.
        final at = lines.elementAtOrNull(index) == current ? index : lines.indexOf(current);
        if (at < 0) return lines;
        return result.removed ? lines.removeAt(at) : lines.replace(at, line);
      });
    }

    return ReceiptLines(
      lines: lines.unlockView,
      amount: amount,
      ratioA: ratioA,
      nameA: nameA,
      nameB: nameB,
      onAdd: () => unawaited(open(null)),
      onEdit: (index) => unawaited(open(index)),
      onSplit: (index, split) => onChanged(
        (lines) => lines.replaceBy(
          index,
          (line) => (name: line.name, amount: line.amount, discount: line.discount, split: split),
        ),
      ),
    );
  }
}
