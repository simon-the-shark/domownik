import "dart:convert";
import "dart:typed_data";

import "package:archive/archive.dart";
import "package:domownik_client/domownik_client.dart";

import "../../../config/household_config.dart";
import "../../../models/household_state.dart";
import "../../../models/person_slot.dart";
import "../../../utils/dates.dart";
import "../../../utils/month_key.dart";

const _xlsx = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";

/// MIME type of [settlementXlsx].
const settlementXlsxMime = _xlsx;

/// Workbook whose summary is formulas over the expense rows, so editing one amount
/// recalculates the balance. Amounts on Wydatki are grosze (integers), matching the app.
Uint8List settlementXlsx({
  required String title,
  required List<Expense> expenses,
  required int correctionA,
  required HouseholdState? household,
}) {
  final last = expenses.length + 1;
  final sheets = {
    "Podsumowanie": _summary(title, last, household),
    "Wydatki": _expenses(expenses, household),
    "Podziały": _splits(last),
    "Korekty": _sheet([
      _row(1, [_text("A1", "Korekta A (gr)"), _number("B1", correctionA)]),
    ]),
  };
  return _workbook(sheets);
}

String _summary(String title, int last, HouseholdState? household) {
  final a = household?.memberBySlot(MemberSlot.a)?.name ?? "A";
  final b = household?.memberBySlot(MemberSlot.b)?.name ?? "B";
  final range = last < 2;
  String sum(String column) => range ? "0" : "SUM('Podziały'!$column${2}:$column$last)";
  // S_A = P_A − U_A + Z_A→B − Z_B→A + correction.
  final balance = range ? "Korekty!B1" : "${sum("B")}-${sum("D")}+${sum("F")}-${sum("G")}+Korekty!B1";
  return _sheet([
    _row(1, [_text("A1", title)]),
    _row(2, [_text("A2", ""), _text("B2", a), _text("C2", b)]),
    _row(3, [_text("A3", "Zapłacone wspólne (P, gr)"), _formula("B3", sum("B")), _formula("C3", sum("C"))]),
    _row(4, [_text("A4", "Udział (U, gr)"), _formula("B4", sum("D")), _formula("C4", sum("E"))]),
    _row(5, [_text("A5", "Za drugą osobę (Z, gr)"), _formula("B5", sum("F")), _formula("C5", sum("G"))]),
    _row(6, [_text("A6", "Korekta (gr)"), _formula("B6", "Korekty!B1"), _formula("C6", "-Korekty!B1")]),
    _row(7, [_text("A7", "Saldo (gr)"), _formula("B7", balance), _formula("C7", "-B7")]),
    _row(8, [_text("A8", "Saldo (zł)"), _formula("B8", "B7/100"), _formula("C8", "C7/100")]),
    _row(9, [_text("A9", "Wspólne konto (gr)"), _formula("B9", sum("H"))]),
  ]);
}

String _expenses(List<Expense> expenses, HouseholdState? household) {
  final rows = <String>[
    _row(1, [
      _text("A1", "Miesiąc"),
      _text("B1", "Data"),
      _text("C1", "Co"),
      _text("D1", "Kwota (gr)"),
      _text("E1", "Podział"),
      _text("F1", "Płatnik"),
      _text("G1", "Proporcja A"),
      _text("H1", "Udział A przy pozycjach (gr)"),
      _text("I1", "Udział B przy pozycjach (gr)"),
    ]),
  ];
  for (final (index, expense) in expenses.indexed) {
    final row = index + 2;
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
        _text("E$row", expense.split.name),
        _text("F$row", payer),
        _number("G$row", _ratio(expense)),
        _number("H$row", expense.shareA),
        _number("I$row", expense.shareB),
      ]),
    );
  }
  return _sheet(rows);
}

int _ratio(Expense expense) {
  if (expense.amount <= 0) return HouseholdConfig.defaultRatioA;
  if (expense.split == SplitKind.household || expense.split == SplitKind.custom) {
    return (expense.shareA * HouseholdConfig.ratioScale / expense.amount).round();
  }
  return HouseholdConfig.defaultRatioA;
}

/// One formula row per expense. Editing Wydatki!D (the amount) flows through here into the summary.
String _splits(int last) {
  final rows = <String>[
    _row(1, [
      _text("A1", "Co"),
      _text("B1", "P A"),
      _text("C1", "P B"),
      _text("D1", "U A"),
      _text("E1", "U B"),
      _text("F1", "Z A"),
      _text("G1", "Z B"),
      _text("H1", "Wspólne konto"),
    ]),
  ];
  for (var row = 2; row <= last; row++) {
    final shared =
        'AND(OR(Wydatki!E$row="household",Wydatki!E$row="custom",Wydatki!E$row="items"),OR(Wydatki!F$row="A",Wydatki!F$row="B"))';
    final paid = 'OR(Wydatki!E$row="household",Wydatki!E$row="custom",Wydatki!E$row="items")';
    // Integer division, the grosz left over goes to whoever paid (A unless the payer is B). Same as splitAmount.
    final shareA =
        'IF($shared,IF(Wydatki!E$row="items",Wydatki!H$row,IF(Wydatki!F$row="B",INT(Wydatki!D$row*Wydatki!G$row/${HouseholdConfig.ratioScale}),Wydatki!D$row-INT(Wydatki!D$row*(${HouseholdConfig.ratioScale}-Wydatki!G$row)/${HouseholdConfig.ratioScale}))),0)';
    rows.add(
      _row(row, [
        _formula("A$row", "Wydatki!C$row"),
        _formula("B$row", 'IF(AND(Wydatki!F$row="A",$paid),Wydatki!D$row,0)'),
        _formula("C$row", 'IF(AND(Wydatki!F$row="B",$paid),Wydatki!D$row,0)'),
        _formula("D$row", shareA),
        _formula("E$row", 'IF($shared,IF(Wydatki!E$row="items",Wydatki!I$row,Wydatki!D$row-D$row),0)'),
        _formula("F$row", 'IF(AND(Wydatki!F$row="A",Wydatki!E$row="onlyB"),Wydatki!D$row,0)'),
        _formula("G$row", 'IF(AND(Wydatki!F$row="B",Wydatki!E$row="onlyA"),Wydatki!D$row,0)'),
        _formula("H$row", 'IF(Wydatki!F$row="joint",Wydatki!D$row,0)'),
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

String _xml(String value) => value.replaceAll("&", "&amp;").replaceAll("<", "&lt;").replaceAll(">", "&gt;");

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
