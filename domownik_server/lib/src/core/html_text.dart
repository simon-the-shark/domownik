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

// Pages and e-mails come from strangers, so the helpers below read them in one pass. A pattern like `<[^>]+>` or
// `<style>.*?</style>` starts over at every "<" that has no end, which takes hours for a page made only of those.

/// [html] with every tag replaced by what [replaceWith] gives for its lowercase name ("p", "/p" for a closing one;
/// empty for a comment or a doctype). A "<" with no ">" after it stays as text.
String replaceTags(String html, String Function(String name) replaceWith) {
  final text = StringBuffer();
  var at = 0;
  while (true) {
    final start = html.indexOf("<", at);
    final end = start < 0 ? -1 : html.indexOf(">", start);
    if (end < 0) break;
    text
      ..write(html.substring(at, start))
      ..write(replaceWith(_tagName.matchAsPrefix(html, start)?.group(1)?.toLowerCase() ?? ""));
    at = end + 1;
  }
  return (text..write(html.substring(at))).toString();
}

final _tagName = RegExp("<(/?[a-zA-Z][a-zA-Z0-9]*)");

/// The elements [name] of [html] in order: the whole opening tag, attributes included, and what is between it and the
/// closing one (null when there is none, as in `<meta>`).
Iterable<({String tag, String? content})> htmlElements(String html, String name) sync* {
  final opening = _opening(name);
  final closing = _closing(name);
  var at = 0;
  var closes = true;
  while (true) {
    final start = opening.allMatches(html, at).firstOrNull?.start;
    final end = start == null ? -1 : html.indexOf(">", start);
    if (end < 0) return;
    final close = closes ? closing.allMatches(html, end + 1).firstOrNull : null;
    // Looked for once: without one here there is none further on either.
    closes = close != null;
    yield (tag: html.substring(start!, end + 1), content: close == null ? null : html.substring(end + 1, close.start));
    at = close?.end ?? end + 1;
  }
}

/// [html] without the elements [name] and what is in them. One that is never closed stays.
String removeElements(String html, String name) {
  final opening = _opening(name);
  final closing = _closing(name);
  final rest = StringBuffer();
  var at = 0;
  while (true) {
    final open = opening.allMatches(html, at).firstOrNull;
    final close = open == null ? null : closing.allMatches(html, open.end).firstOrNull;
    if (close == null) break;
    rest
      ..write(html.substring(at, open!.start))
      ..write(" ");
    at = close.end;
  }
  return (rest..write(html.substring(at))).toString();
}

RegExp _opening(String name) => RegExp("<$name(?=[\\s/>])", caseSensitive: false);
RegExp _closing(String name) => RegExp("</$name\\s*>", caseSensitive: false);
