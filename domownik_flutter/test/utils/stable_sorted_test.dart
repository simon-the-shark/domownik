import "package:domownik/utils/stable_sorted.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("equal elements keep their order, also in long lists", () {
    final entries = [for (var i = 0; i < 200; i++) (group: i % 3, index: i)];
    final sorted = entries.stableSortedBy((entry) => entry.group);
    for (final group in [0, 1, 2]) {
      final indexes = [
        for (final entry in sorted)
          if (entry.group == group) entry.index,
      ];
      expect(indexes, [...indexes]..sort());
    }
    expect([for (final entry in sorted) entry.group], [for (final entry in sorted) entry.group]..sort());
  });
}
