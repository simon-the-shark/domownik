import "dart:convert";
import "dart:typed_data";

import "package:archive/archive.dart";
import "package:domownik_client/domownik_client.dart";

import "../../../config/household_config.dart";
import "../../../i18n/strings.g.dart";
import "../../../models/household_state.dart";
import "../../../models/person_slot.dart";
import "../../../utils/dates.dart";
import "../../../utils/expense_labels.dart";
import "../../../utils/expense_split.dart";
import "../../../utils/money.dart";
import "../../../utils/month_key.dart";
import "../../../utils/personal_expense.dart";

const _xlsx = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";

/// MIME type of [settlementXlsx].
const settlementXlsxMime = _xlsx;

/// Workbook whose summary is formulas over the expense rows, so editing one amount recalculates the balance. Amounts
/// are shown in złoty; the formulas turn them into grosze (whole numbers) first, so every split matches the app.
///
/// The split and payer columns hold codes (`household`, `A`, `joint`, …) because the formulas compare against them. The
/// part of an expense for someone else has its own column and is left out of every step. Someone else's personal
/// expenses (see [isPartnerPersonal]) are one row with the month's sum.
Uint8List settlementXlsx({
  required String title,
  required List<Expense> expenses,
  required int correctionA,
  required HouseholdState household,
}) {
  final labels = t.settlement.export;
  final names = labels.sheets;
  final hidden = _personalSums(expenses, household);
  final last = expenses.where((expense) => !isPartnerPersonal(expense, household)).length + hidden.length + 1;
  return _workbook({
    names.summary: _summary(title, last, household),
    names.expenses: _expenses(expenses, hidden, household),
    names.splits: _splits(last),
    names.corrections: _sheet([
      _row(1, [_text("A1", labels.correctionA), _money("B1", correctionA)]),
    ]),
  });
}

typedef _PersonalSum = ({String month, String name, String payer, SplitKind split, int amount});

/// Someone else's personal expenses, one sum per month and person.
List<_PersonalSum> _personalSums(List<Expense> expenses, HouseholdState household) {
  final sums = <(String, UuidValue?), _PersonalSum>{};
  for (final expense in expenses) {
    if (expense.ours == 0 || !isPartnerPersonal(expense, household)) continue;
    final month = monthKey(readDay(expense.spentOn));
    final key = (month, expense.payerId);
    sums[key] = (
      month: month,
      name: household.memberById(expense.payerId)?.name ?? "",
      payer: _payer(expense, household),
      split: expense.split,
      amount: (sums[key]?.amount ?? 0) + expense.ours,
    );
  }
  return sums.values.toList();
}

String _payer(Expense expense, HouseholdState household) => switch (household.slotOf(expense.payerId)) {
  PersonSlot.a => "A",
  PersonSlot.b => "B",
  null => "joint",
};

/// A reference to [cell] on another sheet; the name is always quoted because translated names contain spaces.
String _on(String sheet, String cell) => "'${sheet.replaceAll("'", "''")}'!$cell";

String _summary(String title, int last, HouseholdState household) {
  final labels = t.settlement.export;
  final (:a, :b) = household.settlerNames;
  final empty = last < 2;
  // In grosze, so that they add up exactly; divided by 100 at the end.
  String sum(String column) => empty ? "0" : "SUM(${_on(labels.sheets.splits, "$column${2}")}:$column$last)";
  final correction = _grosze(_on(labels.sheets.corrections, "B1"));
  // S_A = P_A − U_A + Z_A→B − Z_B→A + correction.
  final balance = empty ? correction : "${sum("B")}-${sum("D")}+${sum("F")}-${sum("G")}+$correction";
  String zloty(String grosze) => "($grosze)/$groszePerZloty";
  return _sheet([
    _row(1, [_text("A1", title)]),
    _row(2, [_text("A2", labels.inZloty), _text("B2", a), _text("C2", b)]),
    _row(3, [_text("A3", labels.paid), _moneyFormula("B3", zloty(sum("B"))), _moneyFormula("C3", zloty(sum("C")))]),
    _row(4, [
      _text("A4", labels.shareOfShared),
      _moneyFormula("B4", zloty(sum("D"))),
      _moneyFormula("C4", zloty(sum("E"))),
    ]),
    _row(5, [_text("A5", labels.forOther), _moneyFormula("B5", zloty(sum("F"))), _moneyFormula("C5", zloty(sum("G")))]),
    _row(6, [
      _text("A6", labels.correction),
      _moneyFormula("B6", zloty(correction)),
      _moneyFormula("C6", zloty("-$correction")),
    ]),
    _row(7, [_text("A7", labels.balance), _moneyFormula("B7", zloty(balance)), _moneyFormula("C7", "-B7")]),
    _row(8, [_text("A8", labels.joint), _moneyFormula("B8", zloty(sum("H")))]),
  ]);
}

/// The columns of the expenses sheet the formulas read.
const _amountColumn = "F";
const _payerColumn = "I";
const _splitColumn = "J";
const _ratioColumn = "K";
const _shareAColumn = "L";
const _shareBColumn = "M";
const _othersColumn = "N";

String _expenses(List<Expense> expenses, List<_PersonalSum> personal, HouseholdState household) {
  final labels = t.settlement.export;
  final rows = <String>[
    _row(1, [
      _text("A1", labels.month),
      _text("B1", labels.date),
      _text("C1", labels.what),
      _text("D1", labels.store),
      _text("E1", labels.category),
      _text("${_amountColumn}1", labels.amount),
      _text("G1", labels.originalAmount),
      _text("H1", labels.originalCurrency),
      _text("${_payerColumn}1", labels.payer),
      _text("${_splitColumn}1", labels.split),
      _text("${_ratioColumn}1", labels.ratioA(scale: HouseholdConfig.ratioScale)),
      _text("${_shareAColumn}1", labels.itemsShare(slot: "A")),
      _text("${_shareBColumn}1", labels.itemsShare(slot: "B")),
      _text("${_othersColumn}1", labels.others),
    ]),
  ];
  for (final expense in expenses) {
    if (isPartnerPersonal(expense, household)) continue;
    final row = rows.length + 1;
    final ratio = _ratio(expense, household.slotOf(expense.payerId));
    final original = expense.originalAmount;
    rows.add(
      _row(row, [
        _text("A$row", monthKey(readDay(expense.spentOn))),
        _text("B$row", formatDay(readDay(expense.spentOn))),
        _text("C$row", expense.title),
        _text("D$row", expense.store ?? ""),
        _text("E$row", expenseCategoryName(expense.category)),
        _money("$_amountColumn$row", expense.amount),
        if (original != null) ...[_money("G$row", original), _text("H$row", expense.currency)],
        _text("$_payerColumn$row", _payer(expense, household)),
        _text("$_splitColumn$row", ratio == null ? _byShares : expense.split.name),
        _number("$_ratioColumn$row", ratio ?? HouseholdConfig.defaultRatioA),
        _money("$_shareAColumn$row", expense.shareA),
        _money("$_shareBColumn$row", expense.shareB),
        _money("$_othersColumn$row", expense.others),
      ]),
    );
  }
  for (final (:month, :name, :payer, :split, :amount) in personal) {
    final row = rows.length + 1;
    rows.add(
      _row(row, [
        _text("A$row", month),
        _text("C$row", labels.personal(name: name)),
        _money("$_amountColumn$row", amount),
        _text("$_payerColumn$row", payer),
        _text("$_splitColumn$row", split.name),
        _number("$_ratioColumn$row", HouseholdConfig.defaultRatioA),
      ]),
    );
  }
  return _sheet(rows);
}

/// A cell in złoty as whole grosze.
String _grosze(String cell) => "ROUND($cell*$groszePerZloty,0)";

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

/// One formula row per expense, in grosze. Editing an amount on the expenses sheet flows through here into the summary.
String _splits(int last) {
  final labels = t.settlement.export;
  final rows = <String>[
    _row(1, [
      _text("A1", labels.what),
      _text("B1", "P A (gr)"),
      _text("C1", "P B (gr)"),
      _text("D1", "U A (gr)"),
      _text("E1", "U B (gr)"),
      _text("F1", "Z A (gr)"),
      _text("G1", "Z B (gr)"),
      _text("H1", "${labels.joint} (gr)"),
    ]),
  ];
  const scale = HouseholdConfig.ratioScale;
  for (var row = 2; row <= last; row++) {
    String cell(String column) => _on(labels.sheets.expenses, "$column$row");
    // The expense without the part for someone else.
    final amount = "(${_grosze(cell(_amountColumn))}-${_grosze(cell(_othersColumn))})";
    final (split, payer, ratio) = (cell(_splitColumn), cell(_payerColumn), cell(_ratioColumn));
    final paid = 'OR($split="household",$split="custom",$split="items")';
    final shared = 'AND($paid,OR($payer="A",$payer="B"))';
    // Integer division, the grosz left over goes to whoever paid (A unless the payer is B). Same as splitAmount.
    final shareA =
        'IF($shared,IF($split="items",${_grosze(cell(_shareAColumn))},IF($payer="B",INT($amount*$ratio/$scale),$amount-INT($amount*($scale-$ratio)/$scale))),0)';
    rows.add(
      _row(row, [
        _formula("A$row", cell("C")),
        _formula("B$row", 'IF(AND($payer="A",$paid),$amount,0)'),
        _formula("C$row", 'IF(AND($payer="B",$paid),$amount,0)'),
        _formula("D$row", shareA),
        _formula("E$row", 'IF($shared,IF($split="items",${_grosze(cell(_shareBColumn))},$amount-D$row),0)'),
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

/// [grosze] as an amount in złoty with two decimals.
String _money(String ref, int grosze) => '<c r="$ref" s="$_moneyStyle"><v>${grosze / groszePerZloty}</v></c>';

String _moneyFormula(String ref, String formula) => '<c r="$ref" s="$_moneyStyle"><f>${_xml(formula)}</f></c>';

String _formula(String ref, String formula) => '<c r="$ref"><f>${_xml(formula)}</f></c>';

/// The cell format of [_styles] for amounts: `#,##0.00` (built-in format 4).
const _moneyStyle = 1;

final _styles = [
  '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>',
  '<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">',
  '<fonts count="1"><font><sz val="11"/><name val="Calibri"/></font></fonts>',
  '<fills count="2"><fill><patternFill patternType="none"/></fill><fill><patternFill patternType="gray125"/></fill></fills>',
  '<borders count="1"><border><left/><right/><top/><bottom/><diagonal/></border></borders>',
  '<cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>',
  '<cellXfs count="2"><xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>',
  '<xf numFmtId="4" fontId="0" fillId="0" borderId="0" xfId="0" applyNumberFormat="1"/></cellXfs>',
  "</styleSheet>",
].join();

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
      '<Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>',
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
      '<Relationship Id="rId${names.length + 1}" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>',
      "</Relationships>",
    ].join(),
  );
  add("xl/styles.xml", _styles);
  for (final (index, name) in names.indexed) {
    add("xl/worksheets/sheet${index + 1}.xml", sheets[name]!);
  }
  return ZipEncoder().encodeBytes(archive);
}
