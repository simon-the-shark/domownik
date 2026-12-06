import "package:flutter_test/flutter_test.dart";

/// Waits (in real time) until [check] passes: database watches report changes after a short delay.
Future<void> eventually(void Function() check, {Duration timeout = const Duration(seconds: 3)}) async {
  final deadline = DateTime.now().add(timeout);
  while (true) {
    try {
      check();
      return;
    } on TestFailure {
      if (DateTime.now().isAfter(deadline)) rethrow;
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
  }
}
