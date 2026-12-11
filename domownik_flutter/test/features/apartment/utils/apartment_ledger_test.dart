import "package:domownik/features/apartment/utils/apartment_format.dart";
import "package:domownik/features/apartment/utils/apartment_ledger.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter_test/flutter_test.dart";

ApartmentEntry _entry(ApartmentEntryKind kind, DateTime month, int amount, String key) =>
    ApartmentEntry(kind: kind, month: month, title: key, amount: amount, key: key);

void main() {
  final november = DateTime.utc(2026, 11);
  final december = DateTime.utc(2026, 12);
  final entries = [
    _entry(ApartmentEntryKind.payment, november, 50000, "2026-11|payment|0"),
    _entry(ApartmentEntryKind.charge, november, -30000, "2026-11|charge|10"),
    _entry(ApartmentEntryKind.charge, november, -20000, "2026-11|charge|2"),
    _entry(ApartmentEntryKind.opening, DateTime.utc(2025), 1000, "2025-01|opening|0"),
    _entry(ApartmentEntryKind.charge, december, -41250, "2026-12|charge|0"),
    _entry(ApartmentEntryKind.currentCharge, december, -30000, "current|1"),
    _entry(ApartmentEntryKind.currentCharge, december, -11250, "current|0"),
  ];

  test("ledgerMonths groups a year by month, newest first, charges before payments", () {
    final months = ledgerMonths(entries, 2026);
    expect(months.map((m) => m.month), [december, november]);
    expect(months.last.lines.map((l) => l.key), ["2026-11|charge|2", "2026-11|charge|10", "2026-11|payment|0"]);
    expect(months.last.total, 0);
  });

  test("ledgerYears skips the current charge", () {
    expect(ledgerYears(entries), [2026, 2025]);
  });

  test("currentCharge sums the parts as a positive amount", () {
    final charge = currentCharge(entries);
    expect(charge.total, 41250);
    expect(charge.parts.map((p) => p.key), ["current|0", "current|1"]);
  });

  test("groupBankAccount groups 26 digits and leaves anything else", () {
    expect(groupBankAccount("12345678901234567890123456"), "12 3456 7890 1234 5678 9012 3456");
    expect(groupBankAccount("abc"), "abc");
  });

  test("signedMoney always writes the sign", () {
    expect(signedMoney(-100), startsWith("−"));
    expect(signedMoney(100), startsWith("+"));
  });
}
