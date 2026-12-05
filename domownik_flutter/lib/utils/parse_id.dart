import "package:domownik_client/domownik_client.dart";

const _nil = "00000000-0000-0000-0000-000000000000";

/// A row id from a URL. A malformed id becomes the nil UUID, which matches nothing, so the screen shows "not found"
/// instead of crashing on a bad deep link.
UuidValue parseId(String id) {
  try {
    return UuidValue.withFormatValidation(id);
  } on FormatException {
    return UuidValue.fromString(_nil);
  }
}
