import "package:domownik/utils/transfer_qr.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  const account = "12345678901234567890123456";

  test("builds the ZBP payload", () {
    expect(
      transferQrPayload(account: "PL12 3456 7890 1234 5678 9012 3456", grosze: 1250, name: "Ola", title: "Listopad"),
      "|PL|$account|001250|Ola|Listopad|||",
    );
  });

  test("fits the fields to their longest allowed length", () {
    expect(
      transferQrPayload(
        account: account,
        grosze: 999999,
        name: "Aleksandra Kowalska-Nowak",
        title: "Rozliczenie|wspólnych wydatków za listopad",
      ),
      "|PL|$account|999999|Aleksandra Kowalska-|Rozliczenie wspólnych wydatków z|||",
    );
  });

  test("leaves an amount that does not fit for the bank app to ask for", () {
    expect(
      transferQrPayload(account: account, grosze: 1000000, name: "Ola", title: "Listopad"),
      "|PL|$account|000000|Ola|Listopad|||",
    );
  });

  test("nothing without a full account, an amount, a name or a title", () {
    expect(transferQrPayload(account: "123", grosze: 1250, name: "Ola", title: "Listopad"), isNull);
    expect(transferQrPayload(account: account, grosze: 0, name: "Ola", title: "Listopad"), isNull);
    expect(transferQrPayload(account: account, grosze: 1250, name: " | ", title: "Listopad"), isNull);
    expect(transferQrPayload(account: account, grosze: 1250, name: "Ola", title: ""), isNull);
  });
}
