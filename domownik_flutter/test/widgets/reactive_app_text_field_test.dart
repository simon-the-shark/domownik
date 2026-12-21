import "package:domownik/widgets/reactive_app_text_field.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:reactive_forms/reactive_forms.dart";

import "../testing/pump_app.dart";

void main() {
  testWidgets("a field that takes over the place of another one writes to its own control", (tester) async {
    final first = FormControl<String>(value: "Dom");
    final second = FormControl<String>(value: "", validators: [Validators.required]);
    addTearDown(first.dispose);
    addTearDown(second.dispose);

    await pumpApp(tester, ReactiveAppTextField<String>(formControl: first));
    await pumpApp(tester, ReactiveAppTextField<String>(formControl: second));
    expect(tester.widget<EditableText>(find.byType(EditableText)).controller.text, "");

    await tester.enterText(find.byType(EditableText), "2FQ8G4");
    expect(second.value, "2FQ8G4");
    expect(first.value, "Dom");
  });
}
