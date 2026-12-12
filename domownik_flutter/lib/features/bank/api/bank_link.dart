import "package:domownik_client/domownik_client.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../../../core/logger.dart";
import "../../../core/serverpod_client.dart";
import "../../../providers/sync_session_provider.dart";

part "bank_link.g.dart";

/// The household's bank connections. The bank is reached only through our server (it keeps the consents and writes
/// payments into the household), so everything here needs the internet; the payments it wrote are local and work
/// offline. State: null while unknown (offline, no shared space yet).
@Riverpod(keepAlive: true)
class BankLink extends _$BankLink {
  @override
  Future<BankStatus?> build() async {
    final space = await _space();
    if (space == null) return null;
    try {
      return await ref.read(serverpodClientProvider).bank.status(space);
    } on Exception catch (e, stackTrace) {
      appLogger.info("Bank status unavailable", e, stackTrace);
      return null;
    }
  }

  /// Banks that can be connected.
  Future<List<BankInfo>> banks() async => ref.read(serverpodClientProvider).bank.banks(await _requireSpace());

  /// Starts a consent at [bankName]; returns the bank's page to open. Throws [BankException] for the card to show.
  Future<Uri> connect(String bankName) async {
    final url = await ref.read(serverpodClientProvider).bank.connect(await _requireSpace(), bankName);
    return Uri.parse(url);
  }

  /// Who pays from an account (a member id, or null for the joint account) and whether it is read.
  Future<void> setAccount(BankAccountInfo account, {required UuidValue? payerId, required bool enabled}) async {
    final space = await _requireSpace();
    state = AsyncData(await ref.read(serverpodClientProvider).bank.setAccount(space, account.id, payerId, enabled));
  }

  /// Reads the banks now; new payments come to the phone with the next sync.
  Future<void> syncNow() async {
    final space = await _requireSpace();
    state = AsyncData(await ref.read(serverpodClientProvider).bank.syncNow(space));
  }

  Future<void> disconnect(BankConnectionInfo connection) async {
    final space = await _requireSpace();
    state = AsyncData(await ref.read(serverpodClientProvider).bank.disconnect(space, connection.id));
  }

  Future<UuidValue?> _space() async {
    final session = await ref.read(syncSessionProvider.future);
    return (await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt))?.spaceUuid;
  }

  Future<UuidValue> _requireSpace() async =>
      await _space() ?? (throw StateError("The household has no shared space yet"));
}
