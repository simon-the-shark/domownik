import "dart:convert";

/// Something a widget or a voice assistant asked for while the app was closed.
sealed class QuickCommand {
  const QuickCommand();
}

/// "Dodaj mleko i chleb do listy": the names as said, one per item.
final class AddToShoppingList extends QuickCommand {
  const AddToShoppingList(this.lines);

  final List<String> lines;
}

/// A shopping list row ticked off on a widget.
final class CheckShoppingItem extends QuickCommand {
  const CheckShoppingItem(this.id);

  final String id;
}

final _separators = RegExp(r"\s*(?:[,;\n]|\s(?:i|oraz|and)\s)\s*", caseSensitive: false, unicode: true);

/// "mleko, chleb i 2 l soku" → ["mleko", "chleb", "2 l soku"].
List<String> splitSpokenList(String text) => [
  for (final part in text.split(_separators))
    if (part.trim().isNotEmpty) part.trim(),
];

/// The commands in the queue the native side writes: one JSON object per line (`{"op": "shopping.add", "text": …}`
/// or `{"op": "shopping.check", "id": …}`). A plain line counts as items to add; anything unreadable is skipped.
List<QuickCommand> parseQuickCommands(String queue) => [
  for (final line in const LineSplitter().convert(queue))
    if (line.trim().isNotEmpty) ?_command(line.trim()),
];

QuickCommand? _command(String line) {
  if (!line.startsWith("{")) return _add(line);
  try {
    return switch (jsonDecode(line)) {
      {"op": "shopping.add", "text": final String text} => _add(text),
      {"op": "shopping.check", "id": final String id} when id.isNotEmpty => CheckShoppingItem(id),
      _ => null,
    };
  } on FormatException {
    return null;
  }
}

AddToShoppingList? _add(String text) {
  final lines = splitSpokenList(text);
  return lines.isEmpty ? null : AddToShoppingList(lines);
}
