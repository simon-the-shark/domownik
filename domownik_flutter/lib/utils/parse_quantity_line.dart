import "package:domownik_client/domownik_client.dart";

import "guess_section.dart";

/// A line like "2 l mleka" split into its parts, with a guessed store section.
typedef QuantityLine = ({String name, double? quantity, String? unit, ShopSection section});

/// Units that are never a product themselves.
const _measures =
    r"szt\.?|sztuk[ia]?|kilogram(?:y|ów|a)?|kilo|kg|gram(?:y|ów|a)?|g|dag|dkg|deko|mililitr(?:y|ów|a)?|litr(?:y|ów|a)?|l|ml|"
    r"op\.?|opak\.?|opakowani[ae]|opakowań";
const _units =
    "($_measures|pęcz(?:ek|ki|ków)|pusz(?:ka|ki|ek)|słoik(?:i|ów)?|butel(?:ka|ki|ek)|kost(?:ka|ki|ek)|łyż(?:ka|ki|ek)|"
    "łyżecz(?:ka|ki|ek)|szklan(?:ka|ki|ek)|ząb(?:ek|ki|ków)|szczypt[ay]|garś(?:ć|cie|ci)|plast(?:er|ry|rów)|"
    "gałąz(?:ka|ki|ek)|głów(?:ka|ki|ek)|krom(?:ka|ki|ek)|kawał(?:ek|ki|ków)|tabliczk[ai]|toreb(?:ka|ki|ek))";

/// Long names of metric units → how they are kept.
const _shortUnits = {"kilo": "kg", "deko": "dag"};
const _shortUnitStems = {"kilogram": "kg", "gram": "g", "mililitr": "ml", "litr": "l"};

const _fractions = {"½": 1 / 2, "⅓": 1 / 3, "⅔": 2 / 3, "¼": 1 / 4, "¾": 3 / 4, "⅛": 1 / 8};

/// "1 500", "1 1/2", "1/2", "1½", "½" or "2,5".
const _number =
    r"(\d{1,3}(?:\s\d{3})+(?![\d/])(?:[.,]\d+)?|(?:\d+\s)?\d+/[1-9]\d*|(?:\d+\s?)?[½⅓⅔¼¾⅛]|\d+(?:[.,]\d+)?)";
const _numberWords = {"pół": 0.5, "półtora": 1.5, "półtorej": 1.5};

final _leading = RegExp(
  "^(?:$_number(?:\\s?[x×](?=\\s+\\D))?|(pół|półtora|półtorej)(?=\\s))\\s*$_units?\\.?\\s+(.+)\$",
  caseSensitive: false,
  unicode: true,
);
final _trailing = RegExp("^(.+?)\\s+(?:[x×]\\s?)?$_number\\s*$_units?\\.?\$", caseSensitive: false, unicode: true);
final _onlyMeasure = RegExp("^(?:$_measures)\\.?\$", caseSensitive: false, unicode: true);
final _onlyNumber = RegExp("^$_number\$", unicode: true);
final _timesPack = RegExp(r"^[x×]\s*\d", caseSensitive: false);
final _kindBefore = RegExp(r"(?:^|\s)(?:typ|nr|numer)\.?$", caseSensitive: false);

/// A bare number this big after a name belongs to it: "mąka 450" is a kind of flour, not 450 flours.
const _numberInName = 100;

/// "2 l mleka", "mleko 2l", "1 1/2 szklanki mąki", "cebula 3 szt." or just "chleb" → name, quantity, unit and a
/// guessed section. A range ("2-3 ząbki czosnku") stays in the name: there is no one number to scale or add up.
QuantityLine? parseQuantityLine(String input) {
  final text = _singleSpaces(input);
  if (text.isEmpty) return null;
  final (:name, :quantity, :unit) = _split(text) ?? (name: text, quantity: null, unit: null);
  return (
    name: name[0].toUpperCase() + name.substring(1),
    quantity: quantity,
    unit: unit == null ? null : _shortUnit(unit.toLowerCase()),
    section: guessSection(name),
  );
}

/// A quantity typed on its own: "1500", "1 500", "1,5", "1/2" or "1½"; null when it is none.
double? parseQuantity(String input) {
  final text = _singleSpaces(input);
  return _onlyNumber.hasMatch(text) ? _value(text) : null;
}

({String name, double? quantity, String? unit})? _split(String text) {
  if (_leading.firstMatch(text) case final match?) {
    final name = match.group(4)!;
    final unit = match.group(3);
    // "2 kg" alone names no product, and "2 x 200 g masła" has two quantities.
    if (unit == null && (_onlyMeasure.hasMatch(name) || _timesPack.hasMatch(name))) return null;
    final number = match.group(1);
    return (
      name: name,
      quantity: number == null ? _numberWords[match.group(2)!.toLowerCase()] : _value(number),
      unit: unit,
    );
  }
  if (_trailing.firstMatch(text) case final match?) {
    final name = match.group(1)!;
    final quantity = _value(match.group(2)!);
    final unit = match.group(3);
    if (unit == null && (quantity == 0 || quantity >= _numberInName || _kindBefore.hasMatch(name))) return null;
    return (name: name, quantity: quantity, unit: unit);
  }
  return null;
}

String _shortUnit(String unit) =>
    _shortUnits[unit] ??
    _shortUnitStems.entries.where((entry) => unit.startsWith(entry.key)).firstOrNull?.value ??
    unit;

double _value(String number) {
  if (_fractions[number[number.length - 1]] case final fraction?) {
    final whole = number.substring(0, number.length - 1).trim();
    return (whole.isEmpty ? 0 : double.parse(whole)) + fraction;
  }
  if (number.contains("/")) {
    final parts = number.split(RegExp(r"[\s/]")).map(double.parse).toList();
    final [..., top, bottom] = parts;
    return (parts.length > 2 ? parts.first : 0) + top / bottom;
  }
  return double.parse(number.replaceAll(" ", "").replaceAll(",", "."));
}

String _singleSpaces(String text) => text.trim().replaceAll(RegExp(r"\s+"), " ");
