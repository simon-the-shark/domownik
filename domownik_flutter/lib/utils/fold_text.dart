const _folded = {"ą": "a", "ć": "c", "ę": "e", "ł": "l", "ń": "n", "ó": "o", "ś": "s", "ź": "z", "ż": "z"};

/// Lower case without Polish diacritics and with single spaces, so "zolw" finds "Żółw".
String foldText(String text) =>
    text.toLowerCase().split("").map((char) => _folded[char] ?? char).join().replaceAll(RegExp(r"[ \t]+"), " ").trim();
