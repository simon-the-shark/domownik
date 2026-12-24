import "dart:convert";
import "dart:typed_data";

import "package:archive/archive.dart";

/// Reads a workbook and calculates its formulas, the way a spreadsheet would: numbers, texts, + - * / =, references,
/// SUM, IF, AND, OR, INT and ROUND, which is all our exports use.
class XlsxFormulas {
  XlsxFormulas(Uint8List bytes) {
    final book = ZipDecoder().decodeBytes(bytes);
    String file(String path) => utf8.decode(book.findFile(path)!.content);
    final names = RegExp('<sheet name="([^"]*)"').allMatches(file("xl/workbook.xml")).map((match) => match[1]!);
    for (final (index, name) in names.indexed) {
      for (final match in _cell.allMatches(file("xl/worksheets/sheet${index + 1}.xml"))) {
        _cells["$name!${match[1]}"] = (_plain(match[2]), _plain(match[3]), _plain(match[4]));
      }
    }
  }

  static final _cell = RegExp('<c r="([A-Z]+[0-9]+)"[^>]*>(?:<is><t>(.*?)</t></is>|<v>(.*?)</v>|<f>(.*?)</f>)</c>');

  /// Text, number or formula of a cell.
  final _cells = <String, (String?, String?, String?)>{};
  final _values = <String, Object>{};

  num number(String sheet, String cell) => _value(sheet, cell) as num;

  Object _value(String sheet, String cell) => _values["$sheet!$cell"] ??= switch (_cells["$sheet!$cell"]) {
    (final text?, _, _) => text,
    (_, final number?, _) => num.parse(number),
    (_, _, final formula?) => _Formula(formula, sheet, _value).run(),
    _ => 0,
  };

  static String? _plain(String? xml) => xml?.replaceAll("&lt;", "<").replaceAll("&gt;", ">").replaceAll("&amp;", "&");
}

class _Formula {
  _Formula(String text, this.sheet, this.value)
    : tokens = RegExp(
        "'(?:[^']|'')*'![A-Z]+[0-9]+|"
        '"[^"]*"|[A-Z]+[0-9]+|[A-Z]+|[0-9.]+|[-+*/=(),:]',
      ).allMatches(text).map((match) => match[0]!).toList();

  final String sheet;
  final Object Function(String sheet, String cell) value;
  final List<String> tokens;
  var at = 0;

  Object run() {
    final result = _compare();
    if (at != tokens.length) throw FormatException("Unexpected ${tokens[at]}", tokens.join(" "));
    return result;
  }

  bool _take(String token) {
    if (at >= tokens.length || tokens[at] != token) return false;
    at++;
    return true;
  }

  Object _compare() {
    final left = _sum();
    return _take("=") ? left == _sum() : left;
  }

  Object _sum() {
    var left = _take("-") ? -(_product() as num) : _product();
    while (true) {
      if (_take("+")) {
        left = (left as num) + (_product() as num);
      } else if (_take("-")) {
        left = (left as num) - (_product() as num);
      } else {
        return left;
      }
    }
  }

  Object _product() {
    var left = _atom();
    while (true) {
      if (_take("*")) {
        left = (left as num) * (_atom() as num);
      } else if (_take("/")) {
        left = (left as num) / (_atom() as num);
      } else {
        return left;
      }
    }
  }

  Object _atom() {
    final token = tokens[at++];
    if (token == "(") {
      final inner = _compare();
      _take(")");
      return inner;
    }
    if (token.startsWith('"')) return token.substring(1, token.length - 1);
    if (num.tryParse(token) case final number?) return number;
    if (_take("(")) return _call(token);
    final (from, cell) = _reference(token);
    return value(from, cell);
  }

  (String, String) _reference(String token) {
    final split = token.lastIndexOf("!");
    return split < 0
        ? (sheet, token)
        : (token.substring(1, split - 1).replaceAll("''", "'"), token.substring(split + 1));
  }

  Object _call(String name) {
    if (name == "SUM") {
      final (from, first) = _reference(tokens[at++]);
      at++; // ":"
      final (_, last) = _reference(tokens[at++]);
      at++; // ")"
      final column = first.replaceAll(RegExp("[0-9]"), "");
      int row(String cell) => int.parse(cell.substring(column.length));
      var total = value(from, first) as num;
      for (var i = row(first) + 1; i <= row(last); i++) {
        total += value(from, "$column$i") as num;
      }
      return total;
    }
    final arguments = [_compare()];
    while (_take(",")) {
      arguments.add(_compare());
    }
    _take(")");
    return switch (name) {
      "IF" => arguments[0] as bool ? arguments[1] : arguments[2],
      "AND" => arguments.every((argument) => argument as bool),
      "OR" => arguments.any((argument) => argument as bool),
      // Only to whole numbers.
      "ROUND" when arguments[1] == 0 => (arguments[0] as num).round(),
      "INT" => (arguments.single as num).floor(),
      _ => throw FormatException("Unknown function $name"),
    };
  }
}
