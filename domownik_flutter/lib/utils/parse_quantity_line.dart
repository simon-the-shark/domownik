import "package:domownik_client/domownik_client.dart";

import "guess_section.dart";

/// A line like "2 l mleka" split into its parts, with a guessed store section.
typedef QuantityLine = ({String name, double? quantity, String? unit, ShopSection section});

const _units =
    r"(szt\.?|sztuk[ia]?|kg|g|dag|dkg|l|ml|op\.?|opak\.?|opakowani[ae]|pęcz(?:ek|ki|ków)|pusz(?:ka|ki|ek)|słoik(?:i|ów)?|butel(?:ka|ki|ek)|kostk[ai]|łyż(?:ka|ki|ek)|łyżecz(?:ka|ki|ek)|szklan(?:ka|ki|ek)|ząb(?:ek|ki|ków)|szczypt[ay])";
final _leading = RegExp(r"^(\d+(?:[.,]\d+)?)\s*" + _units + r"?\.?\s+(.+)$", caseSensitive: false, unicode: true);
final _trailing = RegExp(r"^(.+?)\s+(\d+(?:[.,]\d+)?)\s*" + _units + r"?\.?$", caseSensitive: false, unicode: true);

/// "2 l mleka", "mleko 2l", "cebula 3 szt." or just "chleb" → name, quantity, unit and a guessed section.
QuantityLine? parseQuantityLine(String input) {
  final text = input.trim().replaceAll(RegExp(r"\s+"), " ");
  if (text.isEmpty) return null;
  String name;
  double? quantity;
  String? unit;
  if (_leading.firstMatch(text) case final match?) {
    quantity = _number(match.group(1)!);
    unit = match.group(2);
    name = match.group(3)!;
  } else if (_trailing.firstMatch(text) case final match?) {
    name = match.group(1)!;
    quantity = _number(match.group(2)!);
    unit = match.group(3);
  } else {
    name = text;
  }
  name = name[0].toUpperCase() + name.substring(1);
  return (name: name, quantity: quantity, unit: unit?.toLowerCase(), section: guessSection(name));
}

double _number(String value) => double.parse(value.replaceAll(",", "."));
