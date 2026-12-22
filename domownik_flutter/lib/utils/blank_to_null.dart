extension BlankToNullX on String {
  /// The trimmed text, or null when there is none: how an optional field is stored.
  String? get blankToNull {
    final trimmed = trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}
