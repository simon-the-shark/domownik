import "package:serverpod/serverpod.dart";
import "package:serverpod_auth_idp_server/core.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../generated/protocol.dart";
import "bank_config.dart";
import "bank_service.dart";
import "enable_banking_api.dart";

/// The household's bank connections (Enable Banking, read-only). The server keeps the consents and writes outgoing
/// payments into "Do przejrzenia"; the app never sees bank credentials or the consent itself. Offered only to the
/// households in `bankSyncSpaceIds` (see [BankConfig]).
class BankEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  /// Set by tests to use a fake Enable Banking.
  static BankService? Function(Session session)? serviceOverride;

  Future<BankStatus> status(Session session, UuidValue space) async {
    await _checkMember(session, space);
    final service = _service(session);
    if (service == null || !service.config.isAllowed(space)) return BankStatus(available: false, connections: []);
    return _statusOf(session, space);
  }

  /// Banks that can be connected.
  Future<List<BankInfo>> banks(Session session, UuidValue space) async {
    final service = await _ready(session, space);
    final banks = await _guard(service.api.aspsps);
    return [for (final bank in banks) BankInfo(name: bank.name, logoUrl: bank.logo)]
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  /// Starts a consent at [bankName]; the app opens the returned page (the bank's login) in the browser. The bank
  /// sends the person back to the server's `/bank/callback`.
  Future<String> connect(Session session, UuidValue space, String bankName) async {
    final service = await _ready(session, space);
    final url = await _guard(
      () => service.startConnection(session, space, session.authenticated!.authUserId, bankName),
    );
    return url.toString();
  }

  /// Who pays from an account (a member, or null for the joint account) and whether it is read.
  Future<BankStatus> setAccount(
    Session session,
    UuidValue space,
    int accountId,
    UuidValue? payerId,
    bool enabled,
  ) async {
    await _ready(session, space);
    final account = await BankAccount.db.findById(session, accountId);
    final connection = account == null ? null : await BankConnection.db.findById(session, account.connectionId);
    if (account == null || connection == null || connection.spaceUuid != space) {
      throw BankException(reason: BankError.notConnected);
    }
    await BankAccount.db.updateRow(session, account.copyWith(enabled: enabled)..payerId = payerId);
    return _statusOf(session, space);
  }

  /// Reads the household's banks now instead of waiting for the next pass.
  Future<BankStatus> syncNow(Session session, UuidValue space) async {
    final service = await _ready(session, space);
    final connections = await BankConnection.db.find(session, where: (t) => t.spaceUuid.equals(space));
    for (final connection in connections) {
      try {
        await service.sync(session, connection);
      } on BankApiException {
        // Stored on the connection; the status shows it.
      }
    }
    return _statusOf(session, space);
  }

  /// Withdraws the consent and forgets the connection. Payments already delivered stay.
  Future<BankStatus> disconnect(Session session, UuidValue space, int connectionId) async {
    final service = await _ready(session, space);
    final connection = await BankConnection.db.findById(session, connectionId);
    if (connection == null || connection.spaceUuid != space) throw BankException(reason: BankError.notConnected);
    await service.disconnect(session, connection);
    return _statusOf(session, space);
  }

  Future<BankStatus> _statusOf(Session session, UuidValue space) async {
    final connections = await BankConnection.db.find(
      session,
      where: (t) => t.spaceUuid.equals(space),
      orderBy: (t) => t.createdAt,
    );
    final accounts = connections.isEmpty
        ? <BankAccount>[]
        : await BankAccount.db.find(
            session,
            where: (t) => t.connectionId.inSet({for (final c in connections) c.id!}),
            orderBy: (t) => t.id,
          );
    return BankStatus(
      available: true,
      connections: [
        for (final connection in connections)
          BankConnectionInfo(
            id: connection.id!,
            bankName: connection.aspspName,
            validUntil: connection.validUntil,
            lastSyncedAt: connection.lastSyncedAt,
            error: connection.lastError == null ? null : BankError.values.asNameMap()[connection.lastError],
            accounts: [
              for (final account in accounts.where((a) => a.connectionId == connection.id))
                BankAccountInfo(
                  id: account.id!,
                  label: account.name == null
                      ? accountLabel(connection.aspspName, account)
                      : "${account.name} ${account.maskedNumber}",
                  maskedNumber: account.maskedNumber,
                  payerId: account.payerId,
                  enabled: account.enabled,
                ),
            ],
          ),
      ],
    );
  }

  /// The service, once the caller is a member and the household may use bank sync.
  Future<BankService> _ready(Session session, UuidValue space) async {
    await _checkMember(session, space);
    final service = _service(session);
    if (service == null || !service.config.isAllowed(space)) throw BankException(reason: BankError.notAvailable);
    return service;
  }

  BankService? _service(Session session) {
    if (serviceOverride case final override?) return override(session);
    final config = BankConfig.fromPasswords(session.serverpod);
    return config == null ? null : BankService(config);
  }

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on BankApiException catch (error) {
      throw BankException(reason: error.reason);
    }
  }

  Future<void> _checkMember(Session session, UuidValue space) async {
    final user = session.authenticated!.authUserId;
    final role = await session.offlineSync.spaces.roleOf(user: user, space: space);
    if (role != OfflineSyncSpaceRole.readWrite) throw BankException(reason: BankError.notMember);
  }
}
