import "dart:convert";
import "dart:math";

import "../core/html_text.dart";
import "../generated/protocol.dart";

// Pages come from strangers and are up to 3 MB: they are read in one pass, and nothing below may start over at every
// tag or go as deep as the page says.

/// A longer tag than this isn't one we look for; patterns for its attributes would take too long on megabytes.
const _maxTag = 4096;

/// How deep a recipe may be nested in the page's data.
const _maxDepth = 20;

/// The most ingredients or steps taken from one page.
const _maxLines = 200;
const _maxServings = 100;

/// Reads a recipe from a web page: the schema.org Recipe in its JSON-LD (what recipe sites publish for search
/// engines), else just the page title and picture from its Open Graph tags. Null when the page has neither.
WebRecipe? parseRecipePage(String html, Uri url) {
  for (final (:tag, :content) in htmlElements(html, "script")) {
    if (content == null || tag.length > _maxTag || !tag.toLowerCase().contains("application/ld+json")) continue;
    final recipe = _findRecipe(_decodeJson(content), _maxDepth);
    if (recipe != null) return _draft(recipe, url, html);
  }
  final title = _pageTitle(html);
  if (title.isEmpty) return null;
  return WebRecipe(
    name: title,
    sourceUrl: url.toString(),
    imageUrl: _absolute(url, _meta(html, "og:image")),
    ingredients: [],
    steps: [],
  );
}

final _controls = RegExp(r"[\x00-\x1f]");
const _cdata = "<![CDATA[";

/// The data in a JSON-LD script; null when it can't be read. Sites wrap it in CDATA or a comment, end it with a
/// semicolon and leave line breaks inside texts, which strict JSON doesn't allow.
Object? _decodeJson(String script) {
  var text = script.replaceAll(_controls, " ");
  final cdata = text.indexOf(_cdata);
  if (cdata >= 0) {
    final end = text.lastIndexOf("]]>");
    text = text.substring(cdata + _cdata.length, end < cdata + _cdata.length ? null : end);
  }
  final start = text.indexOf(RegExp(r"[{\[]"));
  final end = max(text.lastIndexOf("}"), text.lastIndexOf("]"));
  if (start < 0 || end < start) return null;
  try {
    return jsonDecode(text.substring(start, end + 1));
  } on FormatException {
    return null;
  }
}

Map<String, Object?>? _findRecipe(Object? json, int depth) {
  if (depth == 0) return null;
  switch (json) {
    case final List<Object?> list:
      for (final item in list) {
        final found = _findRecipe(item, depth - 1);
        if (found != null) return found;
      }
    case final Map<String, Object?> map:
      final type = map["@type"];
      final isRecipe = type == "Recipe" || (type is List && type.contains("Recipe"));
      if (isRecipe) return map;
      return _findRecipe(map["@graph"], depth - 1) ?? _findRecipe(map["mainEntity"], depth - 1);
  }
  return null;
}

WebRecipe _draft(Map<String, Object?> recipe, Uri url, String html) {
  final name = _clean(_string(recipe["name"]) ?? "");
  return WebRecipe(
    name: name.isEmpty ? _pageTitle(html) : name,
    sourceUrl: url.toString(),
    imageUrl: _absolute(url, _image(recipe["image"], _maxDepth)),
    servings: _servings(recipe["recipeYield"]),
    minutes: _minutes(recipe["totalTime"]) ?? _sumMinutes(recipe["prepTime"], recipe["cookTime"]),
    ingredients: _list(recipe["recipeIngredient"] ?? recipe["ingredients"])
        .map((item) => _clean(_string(item) ?? ""))
        .where((line) => line.isNotEmpty)
        .take(_maxLines)
        .toList(),
    steps: _steps(recipe["recipeInstructions"], _maxDepth).where((step) => step.isNotEmpty).take(_maxLines).toList(),
  );
}

List<Object?> _list(Object? value) => switch (value) {
  null => const [],
  final List<Object?> list => list,
  _ => [value],
};

String? _string(Object? value) => switch (value) {
  final String text => text,
  final num number => "$number",
  _ => null,
};

String? _image(Object? value, int depth) => switch (value) {
  _ when depth == 0 => null,
  final String url => url,
  final List<Object?> list when list.isNotEmpty => _image(list.first, depth - 1),
  final Map<String, Object?> object => _string(object["url"]) ?? _string(object["contentUrl"]),
  _ => null,
};

/// "12 porcji", "4-6 osób": the number that counts people, also after the size of the baking tin.
final _portions = RegExp(
  r"(?<!\d)(\d{1,3})(?:\s*[-–]\s*\d{1,3})?\s*(?:porc|osób|os\.|szt|serving|portion|people)",
  caseSensitive: false,
);

/// Any other number, unless it measures something ("24x28 cm", "1,5 l").
final _bareNumber = RegExp(
  r"(?<![\dx×.,])(\d{1,3})(?![\dx×]|[.,]\d|\s*(?:[x×]|cm|mm|ml|l\b|g\b|kg))",
  caseSensitive: false,
);

int? _servings(Object? value) {
  for (final item in _list(value)) {
    final text = _string(item) ?? "";
    final match = _portions.firstMatch(text) ?? _bareNumber.firstMatch(text.replaceFirst(RegExp(r"\.0+$"), ""));
    final servings = int.tryParse(match?.group(1) ?? "");
    if (servings != null && servings > 0 && servings <= _maxServings) return servings;
  }
  return null;
}

/// ISO 8601 durations as used by schema.org: "PT1H30M", "P0DT0H45M", "P0Y0M0DT0H45M0.000S".
final _duration = RegExp(r"^P(?:\d+Y)?(?:\d+M)?(?:\d+W)?(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:\d+(?:[.,]\d+)?S)?)?$");

int? _minutes(Object? value) {
  final match = _duration.firstMatch((_string(value) ?? "").trim());
  if (match == null) return null;
  int part(int group) => int.tryParse(match.group(group) ?? "") ?? 0;
  final total = part(1) * Duration.minutesPerDay + part(2) * Duration.minutesPerHour + part(3);
  return total > 0 ? total : null;
}

int? _sumMinutes(Object? prep, Object? cook) {
  final a = _minutes(prep);
  final b = _minutes(cook);
  if (a == null && b == null) return null;
  return (a ?? 0) + (b ?? 0);
}

Iterable<String> _steps(Object? value, int depth) sync* {
  if (depth == 0) return;
  for (final item in _list(value)) {
    switch (item) {
      case final String text:
        yield* _lines(text, breaks: !_blockTag.hasMatch(text));
      case {"itemListElement": final Object nested}:
        yield* _steps(nested, depth - 1);
      case final Map<String, Object?> step:
        yield* _lines(_string(step["text"]) ?? _string(step["name"]) ?? "", breaks: false);
    }
  }
}

/// Tags that end a line, as written or with their "<" encoded.
final _blockTag = RegExp(r"(?:<|&lt;)/?(?:p|li|br|div|h[1-6])\b", caseSensitive: false);
const _blocks = {"p", "li", "br", "div", "ol", "ul", "h1", "h2", "h3", "h4", "h5", "h6"};

/// The lines of an HTML [text]: paragraphs, list items and `<br>`, and with [breaks] also plain line breaks.
Iterable<String> _lines(String text, {required bool breaks}) {
  String strip(String html) => replaceTags(html, (name) => _blocks.contains(name.replaceFirst("/", "")) ? "\n" : " ");
  final plain = _decode(strip(breaks ? text : text.replaceAll(RegExp(r"[\r\n]"), " ")));
  // Some sites encode the tags themselves: "&lt;p&gt;Zagnieć ciasto.&lt;/p&gt;".
  final lines = _encodedTag.hasMatch(plain) ? strip(plain) : plain;
  return lines.split("\n").map((line) => line.replaceAll(RegExp(r"\s+"), " ").trim());
}

final _encodedTag = RegExp("</?[a-zA-Z][^<>]*>");

/// Entities common in recipes, next to the ones [decodeEntities] knows.
const _named = {
  "deg": "°",
  "ndash": "–",
  "mdash": "—",
  "hellip": "…",
  "bdquo": "„",
  "rdquo": "”",
  "ldquo": "“",
  "lsquo": "‘",
  "rsquo": "’",
  "sbquo": "‚",
  "laquo": "«",
  "raquo": "»",
  "times": "×",
  "frac12": "½",
  "frac14": "¼",
  "frac34": "¾",
  "bull": "•",
  "middot": "·",
  "shy": "",
};
final _entity = RegExp("&([a-z]+[0-9]*);");

String _decode(String text) =>
    decodeEntities(text.replaceAllMapped(_entity, (match) => _named[match.group(1)] ?? match.group(0)!));

String _pageTitle(String html) {
  final title = _meta(html, "og:title") ?? "";
  return title.isEmpty ? _clean(htmlElements(html, "title").firstOrNull?.content ?? "") : title;
}

final _attribute = RegExp(r"""([a-zA-Z:-]+)\s*=\s*(?:"([^"]*)"|'([^']*)')""");

String? _meta(String html, String property) {
  for (final (:tag, content: _) in htmlElements(html, "meta")) {
    if (tag.length > _maxTag) continue;
    final attributes = {
      for (final match in _attribute.allMatches(tag)) match.group(1)!.toLowerCase(): match.group(2) ?? match.group(3)!,
    };
    if ((attributes["property"] ?? attributes["name"])?.toLowerCase() != property) continue;
    if (attributes["content"] case final content?) return _clean(content);
  }
  return null;
}

/// Null also for an address that can't be read: a recipe without its picture is better than none.
String? _absolute(Uri page, String? url) {
  final address = url == null || url.isEmpty ? null : Uri.tryParse(url);
  return address == null ? null : page.resolveUri(address).toString();
}

/// Strips tags, decodes entities and collapses whitespace.
String _clean(String text) => _lines(text, breaks: false).where((line) => line.isNotEmpty).join(" ");
