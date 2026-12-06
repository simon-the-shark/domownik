import "package:domownik/utils/quick_command.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("a spoken list splits into items", () {
    expect(splitSpokenList("mleko, chleb i 2 l soku"), ["mleko", "chleb", "2 l soku"]);
    expect(splitSpokenList("milk and bread"), ["milk", "bread"]);
    expect(splitSpokenList("  "), isEmpty);
    // "i" inside a word is not a separator.
    expect(splitSpokenList("imbir"), ["imbir"]);
  });

  test("the queue: JSON lines, plain lines, junk skipped", () {
    final commands = parseQuickCommands(
      '{"op":"shopping.add","text":"mleko i jajka"}\n'
      "masło\n"
      '{"op":"shopping.check","id":"0190a3f2-0000-7000-8000-000000000001"}\n'
      '{"op":"unknown"}\n'
      "{broken\n"
      "\n",
    );
    expect(commands, hasLength(3));
    expect((commands[0] as AddToShoppingList).lines, ["mleko", "jajka"]);
    expect((commands[1] as AddToShoppingList).lines, ["masło"]);
    expect((commands[2] as CheckShoppingItem).id, "0190a3f2-0000-7000-8000-000000000001");
  });
}
