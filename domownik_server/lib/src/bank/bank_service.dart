import "dart:convert";
import "dart:math";

import "package:crypto/crypto.dart";
import "package:serverpod/serverpod.dart";
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../generated/protocol.dart";
import "../inbox/mail_classifier.dart";
import "bank_config.dart";
import "enable_banking_api.dart";

/// How long the person has to approve the consent at the bank.
const bankAuthTimeout = Duration(minutes: 15);

/// Consent asked for when the bank does not say its limit; banks allow 90 to 180 days.
const bankConsentDefault = Duration(days: 90);
const bankConsentMax = Duration(days: 180);

/// Accounts are read this often. Banks allow four reads a day without the person present.
const bankSyncInterval = Duration(hours: 6);

/// The first read of a new account goes this far back.
const bankFirstSyncDays = 30;

/// Every read goes this far behind the last one, for payments booked late.
const bankOverlapDays = 7;

/// A payment matches an expense of the same amount up to this many days apart (cards book a few days late).
const bankMatchDays = 3;

/// Dismissed payments are deleted after this long.
const bankDismissedKeep = Duration(days: 90);

/// The household's bank consents through Enable Banking: starting and finishing a consent, reading the accounts and
/// delivering outgoing payments to "Do przejrzenia". Shared by the endpoint, the callback route and the poller.
class BankService {
  BankService(this.config, {EnableBankingApi? api}) : api = api ?? EnableBankingApi(config);

  final BankConfig config;
  final EnableBankingApi api;

  /// Starts a consent at [aspspName] for [user] of [space]; returns the bank's page.
  Future<Uri> startConnection(Session session, UuidValue space, UuidValue user, String aspspName) async {
    final now = DateTime.now().toUtc();
    await BankAuthState.db.deleteWhere(session, where: (t) => t.expiresAt < now);
    final banks = await api.aspsps();
    final bank = banks.where((b) => b.name == aspspName).firstOrNull;
    if (bank == null) throw const BankApiException(BankError.unreachable, "unknown bank");
    final consent = bank.maxConsent == null || bank.maxConsent! > bankConsentMax
        ? (bank.maxConsent == null ? bankConsentDefault : bankConsentMax)
        : bank.maxConsent!;
    final state = _randomToken();
    await BankAuthState.db.insertRow(
      session,
      BankAuthState(
        state: state,
        spaceUuid: space,
        userId: user,
        aspspName: aspspName,
        expiresAt: now.add(bankAuthTimeout),
      ),
    );
    return api.startAuth(aspspName: aspspName, state: state, validUntil: now.add(consent));
  }

  /// Finishes a consent when the bank sends the person back with [state] and [code]. The state is used once.
  /// A new consent replaces the household's earlier one for the same accounts (see [replacedConnections]); other
  /// connections at the same bank, e.g. the other person's, stay.
  Future<BankConnection> finishConnection(Session session, String state, String code) async {
    final now = DateTime.now().toUtc();
    final pending = await BankAuthState.db.findFirstRow(session, where: (t) => t.state.equals(state));
    if (pending == null) throw const BankApiException(BankError.authFailed, "unknown state");
    await BankAuthState.db.deleteRow(session, pending);
    if (pending.expiresAt.isBefore(now)) throw const BankApiException(BankError.authFailed, "expired state");
    if (!config.isAllowed(pending.spaceUuid)) throw const BankApiException(BankError.notAvailable);

    final created = await api.createSession(code);
    final payer = await _memberOf(session, pending.spaceUuid, pending.userId);
    final sameBank = await BankConnection.db.find(
      session,
      where: (t) => t.spaceUuid.equals(pending.spaceUuid) & t.aspspName.equals(pending.aspspName),
    );
    final sameBankAccounts = sameBank.isEmpty
        ? <BankAccount>[]
        : await BankAccount.db.find(session, where: (t) => t.connectionId.inSet({for (final c in sameBank) c.id!}));
    final newHashes = {
      for (final account in created.accounts)
        if (account.iban case final iban?) ibanHash(iban),
    };
    final earlier = replacedConnections(sameBank, sameBankAccounts, newHashes: newHashes, userId: pending.userId);
    final previousAccounts = [
      for (final account in sameBankAccounts)
        if (earlier.any((c) => c.id == account.connectionId)) account,
    ];
    for (final old in earlier) {
      await _endSession(session, old);
      await BankConnection.db.deleteRow(session, old);
    }

    final connection = await BankConnection.db.insertRow(
      session,
      BankConnection(
        spaceUuid: pending.spaceUuid,
        aspspName: pending.aspspName,
        sessionId: created.id,
        validUntil: created.validUntil ?? now.add(bankConsentDefault),
        ownerUserId: pending.userId,
        createdAt: now,
      ),
    );
    final firstDay = DateTime.utc(now.year, now.month, now.day).subtract(const Duration(days: bankFirstSyncDays));
    for (final account in created.accounts) {
      final hash = account.iban == null ? null : ibanHash(account.iban!);
      // Reconnecting keeps each account's payer, switch and history.
      final before = previousAccounts.where((a) => hash != null && a.ibanHash == hash).firstOrNull;
      await BankAccount.db.insertRow(
        session,
        BankAccount(
          connectionId: connection.id!,
          accountUid: account.uid,
          ibanHash: hash,
          maskedNumber: maskNumber(account.iban),
          name: account.name,
          currency: account.currency,
          payerId: before == null ? payer : before.payerId,
          enabled: before?.enabled ?? true,
          syncedFrom: before?.syncedFrom ?? firstDay,
        ),
      );
    }
    session.log("Bank: connected, ${created.accounts.length} account(s)", level: LogLevel.info);
    return connection;
  }

  /// Reads every enabled account of [connection] and delivers new payments. Errors are stored on the connection
  /// and rethrown.
  Future<BankConnection> sync(Session session, BankConnection connection) async {
    final now = DateTime.now().toUtc();
    try {
      if (!connection.validUntil.isAfter(now)) throw const BankApiException(BankError.consentExpired, "valid until");
      final accounts = await BankAccount.db.find(session, where: (t) => t.connectionId.equals(connection.id));
      final own = await _householdIbanHashes(session, connection.spaceUuid);
      var delivered = 0;
      for (final account in accounts.where((a) => a.enabled)) {
        final last = connection.lastSyncedAt;
        final overlapFrom = last?.subtract(const Duration(days: bankOverlapDays));
        final from = overlapFrom == null || overlapFrom.isBefore(account.syncedFrom) ? account.syncedFrom : overlapFrom;
        final read = await api.transactions(account.accountUid, from: from);
        delivered += await deliverTransactions(
          session,
          connection: connection,
          account: account,
          transactions: read,
          ownIbanHashes: own,
        );
      }
      session.log("Bank: read ${accounts.length} account(s), $delivered new payment(s)", level: LogLevel.info);
      return await BankConnection.db.updateRow(session, connection.copyWith(lastSyncedAt: now)..lastError = null);
    } on BankApiException catch (error) {
      session.log("Bank: read failed: $error", level: LogLevel.info);
      await BankConnection.db.updateRow(session, connection.copyWith(lastError: error.reason.name));
      rethrow;
    }
  }

  /// Withdraws the consent at Enable Banking and forgets the connection. Delivered payments stay in the household.
  Future<void> disconnect(Session session, BankConnection connection) async {
    await _endSession(session, connection);
    await BankConnection.db.deleteRow(session, connection);
  }

  /// One pass of the poller: reads every connection that is due, then tidies up.
  Future<void> tick(Session session) async {
    final now = DateTime.now().toUtc();
    for (final connection in await BankConnection.db.find(session)) {
      if (!config.isAllowed(connection.spaceUuid)) continue;
      if (connection.lastError == BankError.consentExpired.name) continue;
      final last = connection.lastSyncedAt;
      if (last != null && now.difference(last) < bankSyncInterval) continue;
      try {
        await sync(session, connection);
      } on BankApiException {
        // Stored on the connection by sync.
      }
    }
    await BankAuthState.db.deleteWhere(session, where: (t) => t.expiresAt < now);
    for (final space in {for (final c in await BankConnection.db.find(session)) c.spaceUuid}) {
      await _dropOldDismissed(session, space, now);
    }
  }

  Future<void> _endSession(Session session, BankConnection connection) async {
    try {
      await api.deleteSession(connection.sessionId);
    } on BankApiException catch (error) {
      // An expired session is gone already; the connection is forgotten either way.
      session.log("Bank: ending the session failed: $error", level: LogLevel.info);
    }
  }

  Future<void> _dropOldDismissed(Session session, UuidValue space, DateTime now) async {
    final writer = await householdWriter(session, space);
    if (writer == null) return;
    final cutoff = now.subtract(bankDismissedKeep);
    await (session.db as OfflineSyncDatabase).transactionForUser(writer, (transaction) async {
      final old = await BankTransaction.db.find(
        session,
        where: (t) => t.status.equals(InboxStatus.dismissed) & (t.createdAt < cutoff),
        transaction: transaction,
      );
      if (old.isNotEmpty) await BankTransaction.db.delete(session, old, transaction: transaction);
    }, spaceId: space);
  }

  /// Hashes of every account number the household connected, to skip transfers between its own accounts.
  Future<Set<String>> _householdIbanHashes(Session session, UuidValue space) async {
    final connections = await BankConnection.db.find(session, where: (t) => t.spaceUuid.equals(space));
    if (connections.isEmpty) return {};
    final accounts = await BankAccount.db.find(
      session,
      where: (t) => t.connectionId.inSet({for (final c in connections) c.id!}),
    );
    return {for (final account in accounts) ?account.ibanHash};
  }

  /// The Member row of [user] in [space], the default payer of the accounts they connect.
  Future<UuidValue?> _memberOf(Session session, UuidValue space, UuidValue user) async {
    final writer = await householdWriter(session, space, prefer: user);
    if (writer == null) return null;
    return (session.db as OfflineSyncDatabase).transactionForUser(
      writer,
      (transaction) async =>
          (await Member.db.findFirstRow(session, where: (t) => t.userId.equals(user), transaction: transaction))?.id,
      spaceId: space,
    );
  }

  static String _randomToken() {
    final random = Random.secure();
    return base64Url.encode([for (var i = 0; i < 32; i++) random.nextInt(256)]).replaceAll("=", "");
  }
}

/// The household's connections at the same bank that a new consent replaces: those sharing an account with it
/// (connecting again), or, when the bank gives no account numbers, those of the same person. Connections of the
/// other person at the same bank stay, so each person can connect their own accounts there.
List<BankConnection> replacedConnections(
  List<BankConnection> sameBank,
  List<BankAccount> sameBankAccounts, {
  required Set<String> newHashes,
  required UuidValue userId,
}) => [
  for (final connection in sameBank)
    if (_replaces(connection, sameBankAccounts.where((a) => a.connectionId == connection.id), newHashes, userId))
      connection,
];

bool _replaces(BankConnection old, Iterable<BankAccount> oldAccounts, Set<String> newHashes, UuidValue userId) {
  final oldHashes = {for (final account in oldAccounts) ?account.ibanHash};
  if (oldHashes.isNotEmpty && newHashes.isNotEmpty) return oldHashes.any(newHashes.contains);
  return old.ownerUserId == userId;
}

/// A member with write access to [space], [prefer] when it still has it. The server writes as them.
Future<UuidValue?> householdWriter(Session session, UuidValue space, {UuidValue? prefer}) async {
  final members = await session.offlineSync.spaces.members(space);
  final writers = [
    for (final MapEntry(:key, :value) in members.entries)
      if (value == OfflineSyncSpaceRole.readWrite) key,
  ];
  if (prefer != null && writers.contains(prefer)) return prefer;
  return writers.firstOrNull;
}

/// Puts the new outgoing payments of [account] into the household (see [planDelivery]). Returns how many payments
/// are new for review.
Future<int> deliverTransactions(
  Session session, {
  required BankConnection connection,
  required BankAccount account,
  required List<BankTransactionData> transactions,
  required Set<String> ownIbanHashes,
}) async {
  final candidates = reviewable(transactions, ownIbanHashes);
  if (candidates.isEmpty) return 0;
  final writer = await householdWriter(session, connection.spaceUuid, prefer: connection.ownerUserId);
  if (writer == null) return 0;

  final keys = {for (final data in candidates) transactionKey(account, data)};
  final days = [for (final data in candidates) data.day]..sort();
  var pending = 0;
  await (session.db as OfflineSyncDatabase).transactionForUser(writer, (transaction) async {
    final known = {
      for (final row in await BankTransaction.db.find(
        session,
        where: (t) => t.externalKey.inSet(keys),
        transaction: transaction,
      ))
        row.externalKey,
    };
    if (known.length == keys.length) return;
    final expenses = await Expense.db.find(
      session,
      where: (t) =>
          (t.spentOn >= days.first.subtract(const Duration(days: bankMatchDays))) &
          (t.spentOn <= days.last.add(const Duration(days: bankMatchDays))),
      transaction: transaction,
    );
    final taken = {
      for (final row in await BankTransaction.db.find(
        session,
        where: (t) => t.savedId.notEquals(null),
        transaction: transaction,
      ))
        ?row.savedId,
    };
    final rows = planDelivery(
      connection: connection,
      account: account,
      candidates: candidates,
      known: known,
      expenses: expenses,
      taken: taken,
      now: DateTime.now().toUtc(),
    );
    pending = rows.where((row) => row.status == InboxStatus.pending).length;
    if (rows.isNotEmpty) await BankTransaction.db.insert(session, rows, transaction: transaction);
  }, spaceId: connection.spaceUuid);
  return pending;
}

/// The payments worth a look: booked, outgoing, and not a transfer between the household's own accounts.
List<BankTransactionData> reviewable(List<BankTransactionData> transactions, Set<String> ownIbanHashes) => [
  for (final data in transactions)
    if (data.booked && data.isDebit && data.amount > 0)
      if (data.counterpartyIban == null || !ownIbanHashes.contains(ibanHash(data.counterpartyIban!))) data,
];

/// The rows to write for [candidates] of [account]: payments under a [known] key were delivered before and are
/// skipped (also a second copy within one read). A payment that matches an expense already in the household
/// (receipt, e-mail) is written as saved, linked to it, so it does not show up for review; [taken] are expenses
/// matched before and grows with each match.
List<BankTransaction> planDelivery({
  required BankConnection connection,
  required BankAccount account,
  required List<BankTransactionData> candidates,
  required Set<String> known,
  required List<Expense> expenses,
  required Set<UuidValue> taken,
  required DateTime now,
}) {
  final seen = {...known};
  final label = accountLabel(connection.aspspName, account);
  final rows = <BankTransaction>[];
  for (final data in candidates) {
    final key = transactionKey(account, data);
    if (!seen.add(key)) continue;
    final match = matchExpense(data, account.payerId, expenses, taken);
    if (match != null) taken.add(match);
    final text = "${data.counterparty ?? ""} ${data.description ?? ""}";
    rows.add(
      BankTransaction(
        status: match == null ? InboxStatus.pending : InboxStatus.saved,
        externalKey: key,
        accountLabel: label,
        payerId: account.payerId,
        amount: data.amount,
        currency: data.currency,
        bookedOn: data.day,
        counterparty: knownVendor(text)?.name ?? _shorten(data.counterparty, 80),
        description: _shorten(data.description, 200),
        category: categoryHint(text),
        savedId: match,
        createdAt: now,
      ),
    );
  }
  return rows;
}

/// The expense [data] most likely is already: same amount and currency, same payer, a few days apart, not matched
/// to another payment. The closest day wins.
UuidValue? matchExpense(
  BankTransactionData data,
  UuidValue? payerId,
  Iterable<Expense> expenses,
  Set<UuidValue> taken,
) {
  Expense? best;
  var bestGap = bankMatchDays + 1;
  for (final expense in expenses) {
    final id = expense.id;
    if (id == null || taken.contains(id)) continue;
    if (expense.payerId != payerId) continue;
    final amount = expense.currency == data.currency ? (expense.originalAmount ?? expense.amount) : null;
    if (amount != data.amount) continue;
    final gap = expense.spentOn.difference(data.day).inDays.abs();
    if (gap < bestGap) {
      best = expense;
      bestGap = gap;
    }
  }
  return best?.id;
}

/// The key a payment is delivered under, the same across reconnections: the account number's hash (or the
/// session's account id) with the bank's reference, or the payment's own details when the bank gives none.
String transactionKey(BankAccount account, BankTransactionData data) {
  final base = account.ibanHash ?? account.accountUid;
  final reference =
      data.reference ??
      "${data.day.toIso8601String()}|${data.amount}|${data.currency}|${data.counterparty ?? ""}|${data.description ?? ""}";
  return sha256.convert(utf8.encode("$base|$reference")).toString();
}

String ibanHash(String iban) => sha256.convert(utf8.encode(normalizeIban(iban))).toString();

/// "•• 1234", from the last four digits.
String maskNumber(String? iban) {
  final digits = (iban ?? "").replaceAll(RegExp(r"\D"), "");
  return digits.length < 4 ? "••" : "•• ${digits.substring(digits.length - 4)}";
}

/// "mBank •• 1234".
String accountLabel(String bank, BankAccount account) => "$bank ${account.maskedNumber}";

String? _shorten(String? text, int max) {
  final clean = text?.replaceAll(RegExp(r"\s+"), " ").trim();
  if (clean == null || clean.isEmpty) return null;
  return clean.length <= max ? clean : "${clean.substring(0, max - 1)}…";
}
