/// A rough key for "is this the same product": lowercase stem of the first word, so "Cebula", "cebule" and
/// "cebuli" match, and "jajka" matches "jajko". Good enough to mark recipe ingredients already on the list.
String productKey(String name) {
  final word = name.trim().toLowerCase().split(RegExp(r"\s+")).first;
  return word.length <= _stem ? word : word.substring(0, _stem);
}

const _stem = 4;
