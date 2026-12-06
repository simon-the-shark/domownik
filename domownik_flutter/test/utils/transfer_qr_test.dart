import "package:domownik/utils/transfer_qr.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("builds the ZBP payload and rejects a short account", () {
    expect(
      transferQrPayload(account: "12 3456 7890 1234 5678 9012 3456", grosze: 1250, name: "Ola", title: "Listopad"),
      "||\n|PLN|12,50|Ola|12345678901234567890123456||Listopad|||",
    );
    expect(transferQrPayload(account: "123", grosze: 1250, name: "Ola", title: "Listopad"), isNull);
    expect(transferQrPayload(account: "12345678901234567890123456", grosze: 0, name: "Ola", title: "Listopad"), isNull);
  });
}
