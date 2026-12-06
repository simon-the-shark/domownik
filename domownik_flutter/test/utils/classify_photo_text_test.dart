import "package:domownik/models/photo_kind.dart";
import "package:domownik/utils/classify_photo_text.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("guesses what the photo shows", () {
    expect(classifyPhotoText("LIDL\nPARAGON FISKALNY\nSUMA PLN 23,10"), PhotoKind.receipt);
    expect(classifyPhotoText("Apap\n500 mg\n24 tabletki powlekane"), PhotoKind.medicine);
    expect(classifyPhotoText("POLISA\nOkres ubezpieczenia do 10.01.2027"), PhotoKind.document);
    expect(classifyPhotoText("Żurek\nSkładniki\n1 l zakwasu\nPrzygotowanie"), PhotoKind.recipe);
    expect(classifyPhotoText("Kot na kanapie"), isNull);
  });
}
