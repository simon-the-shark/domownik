import "package:domownik_server/src/apartment/apartment_writer.dart";
import "package:domownik_server/src/apartment/tomojdom_api.dart";
import "package:test/test.dart";

typedef _Row = ({String key, String text});

void main() {
  test("planMirror adds, updates and removes by key, each key once", () {
    final plan = planMirror<_Row>(
      stored: const [(key: "a", text: "old"), (key: "gone", text: ""), (key: "a", text: "left by an error")],
      wanted: const [(key: "a", text: "new"), (key: "b", text: "first"), (key: "b", text: "listed twice")],
      keyOf: (row) => row.key,
    );
    expect(plan.insert, const [(key: "b", text: "first")]);
    expect(plan.update, const [(wanted: (key: "a", text: "new"), stored: (key: "a", text: "old"))]);
    expect(plan.delete, const [(key: "a", text: "left by an error"), (key: "gone", text: "")]);
  });

  test("setCookies empties the deleted cookies and leaves out broken ones", () {
    final cookies = setCookies([
      "fp=1; Path=/; HttpOnly",
      "old=2; Max-Age=0",
      "past=3; Expires=Wed, 01 Jan 2020 00:00:00 GMT",
      "=broken",
    ], DateTime.utc(2026, 12, 20));
    expect(cookies, {"fp": "1", "old": "", "past": ""});
  });
}
