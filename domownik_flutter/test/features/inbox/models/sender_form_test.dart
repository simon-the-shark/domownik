import "package:domownik/features/inbox/models/sender_form.dart";
import "package:flutter_test/flutter_test.dart";
import "package:reactive_forms/reactive_forms.dart";

void main() {
  test("only what the server keeps passes", () {
    bool valid(String sender) => const SenderValidator().validate(FormControl<String>(value: sender)) == null;
    for (final sender in ["faktury@dostawca.pl", " Jan.Kowalski+dom@mail.example.com ", "@pge.pl"]) {
      expect(valid(sender), isTrue, reason: sender);
    }
    // The server would drop these without a word.
    for (final sender in ["pge.pl", "@pge", "a b@pge.pl", "a'b@pge.pl", "@pge.pl,", "<a@pge.pl>", "faktury@żółw.pl"]) {
      expect(valid(sender), isFalse, reason: sender);
    }
  });
}
