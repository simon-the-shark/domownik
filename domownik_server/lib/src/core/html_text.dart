/// Named entities found in Polish mail and recipe pages.
const _named = {"nbsp": " ", "amp": "&", "lt": "<", "gt": ">", "quot": '"', "apos": "'", "oacute": "ó", "Oacute": "Ó"};

final _entity = RegExp("&(?:#([xX][0-9a-fA-F]{1,8}|[0-9]{1,10})|([a-zA-Z]+));");

/// Decodes the HTML entities in [text] once, so "&amp;lt;" is the text "&lt;" and not a "<". A number that is no
/// character becomes a space; a name not listed here stays as written.
String decodeEntities(String text) => text.replaceAllMapped(_entity, (match) {
  final name = match.group(2);
  if (name != null) return _named[name] ?? match.group(0)!;
  final digits = match.group(1)!;
  final code = digits.startsWith(RegExp("[xX]")) ? int.parse(digits.substring(1), radix: 16) : int.parse(digits);
  final isCharacter = code > 0 && code <= 0x10ffff && (code < 0xd800 || code > 0xdfff);
  return isCharacter ? String.fromCharCode(code) : " ";
});
