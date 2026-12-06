import "package:riverpod_annotation/riverpod_annotation.dart";
import "package:shared_preferences/shared_preferences.dart";

part "payout_details_provider.g.dart";

/// Account and BLIK phone kept on this phone, so the settlement can show a transfer QR.
class PayoutDetails {
  const PayoutDetails({this.account = "", this.name = "", this.blik = ""});

  final String account;
  final String name;
  final String blik;
}

@Riverpod(keepAlive: true)
class PayoutDetailsNotifier extends _$PayoutDetailsNotifier {
  static const _account = "payout.account";
  static const _name = "payout.name";
  static const _blik = "payout.blik";

  @override
  Future<PayoutDetails> build() async {
    final prefs = await SharedPreferences.getInstance();
    return PayoutDetails(
      account: prefs.getString(_account) ?? "",
      name: prefs.getString(_name) ?? "",
      blik: prefs.getString(_blik) ?? "",
    );
  }

  Future<void> save({required String account, required String name, required String blik}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_account, account.replaceAll(RegExp(r"\s"), ""));
    await prefs.setString(_name, name.trim());
    await prefs.setString(_blik, blik.trim());
    state = AsyncData(
      PayoutDetails(account: account.replaceAll(RegExp(r"\s"), ""), name: name.trim(), blik: blik.trim()),
    );
  }
}
