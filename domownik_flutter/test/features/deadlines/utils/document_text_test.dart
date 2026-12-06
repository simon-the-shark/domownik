import "package:domownik/features/deadlines/utils/document_text.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("a car insurance policy: the end of the period", () {
    final scan = parseDocument("POLISA OC/AC\nOkres ubezpieczenia: od 11.01.2026 do 10.01.2027\nWystawiono 2025-12-20");
    expect(scan.type, DeadlineType.carInsurance);
    expect(scan.due, DateTime(2027, 1, 10));
  });

  test("an inspection beats the insurance word; no date, no type", () {
    expect(
      parseDocument("Badanie techniczne pojazdu, ubezpieczenie OC\nnastępne 31.02.2027 03.03.2027").type,
      DeadlineType.carInspection,
    );
    expect(parseDocument("Badanie techniczne\nnastępne 31.02.2027").due, isNull);
    expect(parseDocument("Lista zakupów"), (type: null, due: null));
  });
}
