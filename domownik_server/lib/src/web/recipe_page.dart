import "dart:convert";

import "../generated/protocol.dart";

/// Reads a recipe from a web page: the schema.org Recipe in its JSON-LD (what recipe sites publish for search
/// engines), else just the page title and picture from its Open Graph tags. Null when the page has neither.
WebRecipe? parseRecipePage(String html, Uri url) {
  for (final match in _jsonLd.allMatches(html)) {
    final Object? json;
    try {
      json = jsonDecode(match.group(1)!.trim());
    } on FormatException {
      continue;
    }
    final recipe = _findRecipe(json);
    if (recipe != null) return _draft(recipe, url);
  }
  final title = _meta(html, "og:title") ?? _title(html);
  if (title == null || title.isEmpty) return null;
  return WebRecipe(
    name: title,
    sourceUrl: url.toString(),
    imageUrl: _absolute(url, _meta(html, "og:image")),
    ingredients: [],
    steps: [],
  );
}

final _jsonLd = RegExp(
  r"""<script[^>]*type\s*=\s*["']application/ld\+json["'][^>]*>([\s\S]*?)</script>""",
  caseSensitive: false,
);

Map<String, Object?>? _findRecipe(Object? json) {
  switch (json) {
    case final List<Object?> list:
      for (final item in list) {
        final found = _findRecipe(item);
        if (found != null) return found;
      }
    case final Map<String, Object?> map:
      final type = map["@type"];
      final isRecipe = type == "Recipe" || (type is List && type.contains("Recipe"));
      if (isRecipe) return map;
      return _findRecipe(map["@graph"]) ?? _findRecipe(map["mainEntity"]);
  }
  return null;
}

WebRecipe _draft(Map<String, Object?> recipe, Uri url) => WebRecipe(
  name: _clean(_string(recipe["name"]) ?? ""),
  sourceUrl: url.toString(),
  imageUrl: _absolute(url, _image(recipe["image"])),
  servings: _servings(recipe["recipeYield"]),
  minutes: _minutes(recipe["totalTime"]) ?? _sumMinutes(recipe["prepTime"], recipe["cookTime"]),
  ingredients: [
    for (final item in _list(recipe["recipeIngredient"] ?? recipe["ingredients"]))
      if (_string(item) case final text? when _clean(text).isNotEmpty) _clean(text),
  ],
  steps: _steps(recipe["recipeInstructions"]).where((step) => step.isNotEmpty).toList(),
);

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

String? _image(Object? value) => switch (value) {
  final String url => url,
  final List<Object?> list when list.isNotEmpty => _image(list.first),
  final Map<String, Object?> object => _string(object["url"]) ?? _string(object["contentUrl"]),
  _ => null,
};

int? _servings(Object? value) {
  for (final item in _list(value)) {
    if (item is num) return item.toInt();
    final digits = RegExp(r"\d+").firstMatch(_string(item) ?? "");
    if (digits != null) return int.parse(digits.group(0)!);
  }
  return null;
}

/// ISO 8601 durations as used by schema.org: "PT1H30M", "P0DT0H45M".
int? _minutes(Object? value) {
  final match = RegExp(r"^P(?:(\d+)D)?(?:T(?:(\d+)H)?(?:(\d+)M)?(?:\d+S)?)?$").firstMatch(_string(value) ?? "");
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

List<String> _steps(Object? value) => [
  for (final item in _list(value))
    ...switch (item) {
      final String text => text.contains("\n") ? text.split("\n").map(_clean) : [_clean(text)],
      final Map<String, Object?> step when step["itemListElement"] != null => _steps(step["itemListElement"]),
      final Map<String, Object?> step => [_clean(_string(step["text"]) ?? _string(step["name"]) ?? "")],
      _ => const <String>[],
    },
];

String? _meta(String html, String property) {
  final tag = RegExp(
    """<meta[^>]+(?:property|name)\\s*=\\s*["']${RegExp.escape(property)}["'][^>]*>""",
    caseSensitive: false,
  ).firstMatch(html)?.group(0);
  if (tag == null) return null;
  final content = RegExp(r"""content\s*=\s*["']([^"']*)["']""", caseSensitive: false).firstMatch(tag)?.group(1);
  return content == null ? null : _clean(content);
}

String? _title(String html) {
  final title = RegExp(r"<title[^>]*>([\s\S]*?)</title>", caseSensitive: false).firstMatch(html)?.group(1);
  return title == null ? null : _clean(title);
}

String? _absolute(Uri page, String? url) => url == null || url.isEmpty ? null : page.resolve(url).toString();

/// Strips tags, decodes the common entities and collapses whitespace.
String _clean(String text) => text
    .replaceAll(RegExp("<[^>]*>"), " ")
    .replaceAllMapped(RegExp("&#(x?)([0-9a-fA-F]+);"), (m) {
      final code = int.tryParse(m.group(2)!, radix: m.group(1)!.isEmpty ? 10 : 16);
      return code == null ? m.group(0)! : String.fromCharCode(code);
    })
    .replaceAll("&nbsp;", " ")
    .replaceAll("&quot;", '"')
    .replaceAll("&apos;", "'")
    .replaceAll("&lt;", "<")
    .replaceAll("&gt;", ">")
    .replaceAll("&amp;", "&")
    .replaceAll(RegExp(r"\s+"), " ")
    .trim();
