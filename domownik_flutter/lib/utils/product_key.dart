/// A rough key for "is this the same product": the stem of the first word, so "Cebula", "cebule" and "cebuli" match and
/// "cukinia" doesn't match "cukier". Good enough to mark recipe ingredients already on the list.
String productKey(String name) => stemWord(_words(name).firstOrNull ?? "");

/// A key for "is this one line of the shopping list": the stems of all words, so "2 cebule" joins "1 cebula" while
/// "ser żółty" stays apart from "ser biały".
String productNameKey(String name) => _words(name).map(stemWord).join(" ");

List<String> _words(String name) =>
    name.toLowerCase().split(RegExp(r"\s+")).where((word) => word.isNotEmpty).toList(growable: false);

/// Case and plural endings of Polish nouns, longer ones first.
const _endings = ["ów", "ia", "ie", "ii", "iu", "a", "e", "i", "o", "u", "y", "ą", "ę"];

/// The shortest stem worth trusting: below it "por" and "pora" would be all endings.
const _minStem = 3;

/// Words whose stem changes in other forms, or would become another product's ("lód" and "lody").
const _irregular = {"sól": "sol", "miód": "miod", "twaróg": "twarog", "lodu": "lód"};

const _softened = {"ś": "s", "ć": "c", "ń": "n", "ź": "z"};

/// [word] (in lower case) without its ending: "cebula", "cebule", "cebuli" → "cebul"; "czosnek", "czosnku" → "czosnk".
/// Rather keeps two forms of one word apart than joins two words.
String stemWord(String word) {
  if (_irregular[word] case final stem?) return stem;
  final ending = _endings
      .where((ending) => word.endsWith(ending) && word.length - ending.length >= _minStem)
      .firstOrNull;
  var stem = ending == null ? word : word.substring(0, word.length - ending.length);
  // The vowel that comes and goes: czosnek → czosnku, cukier → cukru, marchew → marchwi.
  for (final (full, short) in const [("ek", "k"), ("ier", "r"), ("ew", "w")]) {
    if (stem.endsWith(full) && stem.length - full.length >= _minStem) {
      stem = stem.substring(0, stem.length - full.length) + short;
    }
  }
  final last = stem.isEmpty ? "" : stem[stem.length - 1];
  return stem.length > _minStem ? stem.substring(0, stem.length - 1) + (_softened[last] ?? last) : stem;
}
