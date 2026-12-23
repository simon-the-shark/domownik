import "dart:convert";
import "dart:typed_data";

import "package:archive/archive.dart";
import "package:domownik_client/domownik_client.dart";

import "../../../config/household_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../models/person_slot.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_split.dart";
import "../../../utils/month_key.dart";

const _xlsx = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";

/// MIME type of [settlementXlsx].
const settlementXlsxMime = _xlsx;

/// Workbook whose summary is formulas over the expense rows, so editing one amount
/// recalculates the balance. Amounts are grosze (integers), matching the app.
///
/// The split and payer columns hold codes (`household`, `A`, `joint`, …) because the formulas compare against them. The
/// part of an expense for someone else has its own column and is left out of every step.
Uint8List settlementXlsx({
  required String title,
  required List<Expense> expenses,
  required int correctionA,
  required HouseholdState? household,
}) {
  final labels = t.settlement.export;
  final names = labels.sheets;
  final last = expenses.length + 1;
  return _workbook({
    names.summary: _summary(title, last, household),
    names.expenses: _expenses(expenses, household),
    names.splits: _splits(last),
    names.corrections: _sheet([
      _row(1, [_text("A1", labels.correctionA), _number("B1", correctionA)]),
    ]),
  });
}

/// A reference to [cell] on another sheet; the name is always quoted because translated names contain spaces.
String _on(String sheet, String cell) => "'${sheet.replaceAll("'", "''")}'!$cell";

String _summary(String title, int last, HouseholdState? household) {
  final labels = t.settlement.export;
  final (:a, :b) = household.settlerNames;
  final empty = last < 2;
  String sum(String column) => empty ? "0" : "SUM(${_on(labels.sheets.splits, "$column${2}")}:$column$last)";
  final correction = _on(labels.sheets.corrections, "B1");
  // S_A = P_A − U_A + Z_A→B − Z_B→A + correction.
  final balance = empty ? correction : "${sum("B")}-${sum("D")}+${sum("F")}-${sum("G")}+$correction";
  return _sheet([
    _row(1, [_text("A1", title)]),
    _row(2, [_text("A2", labels.inGrosze), _text("B2", a), _text("C2", b)]),
    _row(3, [_text("A3", labels.paid), _formula("B3", sum("B")), _formula("C3", sum("C"))]),
    _row(4, [_text("A4", labels.shareOfShared), _formula("B4", sum("D")), _formula("C4", sum("E"))]),
    _row(5, [_text("A5", labels.forOther), _formula("B5", sum("F")), _formula("C5", sum("G"))]),
    _row(6, [_text("A6", labels.correction), _formula("B6", correction), _formula("C6", "-$correction")]),
    _row(7, [_text("A7", labels.balance), _formula("B7", balance), _formula("C7", "-B7")]),
    _row(8, [_text("A8", labels.balanceInZloty), _formula("B8", "B7/100"), _formula("C8", "C7/100")]),
    _row(9, [_text("A9", labels.joint), _formula("B9", sum("H"))]),
  ]);
}

String _expenses(List<Expense> expenses, HouseholdState? household) {
  final labels = t.settlement.export;
  final rows = <String>[
    _row(1, [
      _text("A1", labels.month),
      _text("B1", labels.date),
      _text("C1", labels.what),
      _text("D1", labels.amount),
      _text("E1", labels.split),
      _text("F1", labels.payer),
      _text("G1", labels.ratioA(scale: HouseholdConfig.ratioScale)),
      _text("H1", labels.itemsShare(slot: "A")),
      _text("I1", labels.itemsShare(slot: "B")),
      _text("J1", labels.others),
    ]),
  ];
  for (final (index, expense) in expenses.indexed) {
    final row = index + 2;
    final ratio = _ratio(expense, household?.slotOf(expense.payerId));
    final payer = switch (household?.slotOf(expense.payerId)) {
      PersonSlot.a => "A",
      PersonSlot.b => "B",
      null => "joint",
    };
    rows.add(
      _row(row, [
        _text("A$row", monthKey(readDay(expense.spentOn))),
        _text("B$row", formatDay(readDay(expense.spentOn))),
        _text("C$row", expense.title),
        _number("D$row", expense.amount),
        _text("E$row", ratio == null ? _byShares : expense.split.name),
        _text("F$row", payer),
        _number("G$row", ratio ?? HouseholdConfig.defaultRatioA),
        _number("H$row", expense.shareA),
        _number("I$row", expense.shareB),
        _number("J$row", expense.others),
      ]),
    );
  }
  return _sheet(rows);
}

/// The code of an expense split by its shares: per receipt line or by typed amounts.
final _byShares = SplitKind.items.name;

/// The ratio that gives exactly the expense's shares, or null when none does (split per line or by typed amounts).
int? _ratio(Expense expense, PersonSlot? payer) {
  if (expense.split != SplitKind.household && expense.split != SplitKind.custom) {
    return expense.split == SplitKind.items ? null : HouseholdConfig.defaultRatioA;
  }
  if (expense.ours <= 0) return HouseholdConfig.defaultRatioA;
  final exact = expense.shareA * HouseholdConfig.ratioScale / expense.ours;
  final step = (exact / HouseholdConfig.ratioStep).round() * HouseholdConfig.ratioStep;
  final saved = (a: expense.shareA, b: expense.shareB);
  return [step, exact.round()]
      .where((ratio) => splitAmount(amount: expense.ours, split: expense.split, ratioA: ratio, payer: payer) == saved)
      .firstOrNull;
}

/// One formula row per expense. Editing an amount on the expenses sheet flows through here into the summary.
String _splits(int last) {
  final labels = t.settlement.export;
  final rows = <String>[
    _row(1, [
      _text("A1", labels.what),
      _text("B1", "P A"),
      _text("C1", "P B"),
      _text("D1", "U A"),
      _text("E1", "U B"),
      _text("F1", "Z A"),
      _text("G1", "Z B"),
      _text("H1", labels.joint),
    ]),
  ];
  const scale = HouseholdConfig.ratioScale;
  for (var row = 2; row <= last; row++) {
    String cell(String column) => _on(labels.sheets.expenses, "$column$row");
    // The expense without the part for someone else.
    final amount = "(${cell("D")}-${cell("J")})";
    final (split, payer, ratio) = (cell("E"), cell("F"), cell("G"));
    final paid = 'OR($split="household",$split="custom",$split="items")';
    final shared = 'AND($paid,OR($payer="A",$payer="B"))';
    // Integer division, the grosz left over goes to whoever paid (A unless the payer is B). Same as splitAmount.
    final shareA =
        'IF($shared,IF($split="items",${cell("H")},IF($payer="B",INT($amount*$ratio/$scale),$amount-INT($amount*($scale-$ratio)/$scale))),0)';
    rows.add(
      _row(row, [
        _formula("A$row", cell("C")),
        _formula("B$row", 'IF(AND($payer="A",$paid),$amount,0)'),
        _formula("C$row", 'IF(AND($payer="B",$paid),$amount,0)'),
        _formula("D$row", shareA),
        _formula("E$row", 'IF($shared,IF($split="items",${cell("I")},$amount-D$row),0)'),
        _formula("F$row", 'IF(AND($payer="A",$split="onlyB"),$amount,0)'),
        _formula("G$row", 'IF(AND($payer="B",$split="onlyA"),$amount,0)'),
        _formula("H$row", 'IF($payer="joint",$amount,0)'),
      ]),
    );
  }
  return _sheet(rows);
}

String _sheet(List<String> rows) => [
  '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
  '<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>${rows.join()}</sheetData></worksheet>',
].join();

String _row(int index, List<String> cells) => '<row r="$index">${cells.join()}</row>';

String _text(String ref, String value) => '<c r="$ref" t="inlineStr"><is><t>${_xml(value)}</t></is></c>';

String _number(String ref, num value) => '<c r="$ref"><v>$value</v></c>';

String _formula(String ref, String formula) => '<c r="$ref"><f>${_xml(formula)}</f></c>';

/// Control characters (they come with text pasted or read from a photo) are not allowed in XML at all: a spreadsheet
/// with one does not open.
final _control = RegExp(r"[\x00-\x08\x0B\x0C\x0E-\x1F]");

String _xml(String value) =>
    value.replaceAll(_control, "").replaceAll("&", "&amp;").replaceAll("<", "&lt;").replaceAll(">", "&gt;");

Uint8List _workbook(Map<String, String> sheets) {
  final names = sheets.keys.toList();
  final archive = Archive();
  void add(String path, String xml) {
    final bytes = utf8.encode(xml);
    archive.addFile(ArchiveFile(path, bytes.length, bytes));
  }

  add(
    "[Content_Types].xml",
    [
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
      '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">',
      '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>',
      '<Default Extension="xml" ContentType="application/xml"/>',
      '<Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>',
      for (var i = 0; i < names.length; i++)
        '<Override PartName="/xl/worksheets/sheet${i + 1}.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>',
      "</Types>",
    ].join(),
  );
  add(
    "_rels/.rels",
    [
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">',
      '<Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>',
      "</Relationships>",
    ].join(),
  );
  add(
    "xl/workbook.xml",
    [
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
      '<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">',
      "<sheets>",
      for (var i = 0; i < names.length; i++) '<sheet name="${_xml(names[i])}" sheetId="${i + 1}" r:id="rId${i + 1}"/>',
      "</sheets>",
      '<calcPr fullCalcOnLoad="1"/>',
      "</workbook>",
    ].join(),
  );
  add(
    "xl/_rels/workbook.xml.rels",
    [
      '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
      '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">',
      for (var i = 0; i < names.length; i++)
        '<Relationship Id="rId${i + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet${i + 1}.xml"/>',
      "</Relationships>",
    ].join(),
  );
  for (final (index, name) in names.indexed) {
    add("xl/worksheets/sheet${index + 1}.xml", sheets[name]!);
  }
  return ZipEncoder().encodeBytes(archive);
}
