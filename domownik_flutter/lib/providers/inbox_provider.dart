import "package:clock/clock.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../core/serverpod_client.dart";
import "../utils/store_changes.dart";
import "household_provider.dart";
import "sync_session_provider.dart";

part "inbox_provider.g.dart";

/// Messages from the household e-mail waiting in "Do przejrzenia", newest first. The server delivers them into the
/// household space; nothing becomes an expense or a deadline until someone approves it.
@riverpod
Stream<IList<InboxDocument>> pendingInbox(Ref ref) async* {
  final session = await ref.watch(syncSessionProvider.future);
  yield* InboxDocument.db
      .watch(session, where: (t) => t.status.equals(InboxStatus.pending), orderBy: (t) => t.receivedAt)
      .map((rows) => rows.reversed.toIList());
}

/// One inbox message, for the form it is being saved through.
@riverpod
Future<InboxDocument?> inboxDocument(Ref ref, String id) async {
  final session = await ref.watch(syncSessionProvider.future);
  return InboxDocument.db.findById(session, UuidValue.fromString(id));
}

/// The household address and its trusted senders (online only: the server keeps them).
@riverpod
Future<MailboxInfo?> mailbox(Ref ref) async {
  final session = await ref.watch(syncSessionProvider.future);
  final space = (await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt))?.spaceUuid;
  if (space == null) return null;
  return ref.read(serverpodClientProvider).inbox.mailbox(space);
}

@Riverpod(keepAlive: true)
class InboxActions extends _$InboxActions {
  @override
  void build() {}

  /// Marks [document] saved as the record [savedId] and hands its files over to that record.
  Future<void> markSaved(InboxDocument document, {required AttachmentOwner kind, required UuidValue savedId}) =>
      writeInHousehold(ref, (session, transaction) async {
        final id = document.id;
        if (id == null) return;
        final files = await Attachment.db.find(session, where: (t) => t.ownerId.equals(id), transaction: transaction);
        for (final file in files) {
          await file
              .copyWith(ownerKind: kind, ownerId: savedId)
              .storeChanges(session, since: file, transaction: transaction);
        }
        await document
            .copyWith(status: InboxStatus.saved, savedId: savedId)
            .storeChanges(session, since: document, transaction: transaction);
      });

  /// An invoice saved as an expense also leaves its payment deadline in the safe.
  Future<void> addPaymentDeadline(InboxDocument document, {required String title}) async {
    final due = document.dueOn;
    if (due == null) return;
    await writeInHousehold(
      ref,
      (session, transaction) => Deadline.db.insertRow(
        session,
        Deadline(
          title: title,
          type: DeadlineType.invoice,
          dueOn: due,
          repeat: DeadlineRepeat.once,
          notes: document.subject,
          createdAt: clock.now().toUtc(),
        ),
        transaction: transaction,
      ),
    );
  }

  Future<void> setStatus(InboxDocument document, InboxStatus status) => writeInHousehold(
    ref,
    (session, transaction) =>
        document.copyWith(status: status).storeChanges(session, since: document, transaction: transaction),
  );

  /// Gives the household its own address (the text after "+"); throws `MailboxAliasException` when it is taken.
  Future<void> setAlias(String alias) async {
    final session = await ref.read(syncSessionProvider.future);
    final space = (await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt))?.spaceUuid;
    if (space == null) return;
    await ref.read(serverpodClientProvider).inbox.setAlias(space, alias.trim().toLowerCase());
    ref.invalidate(mailboxProvider);
  }

  /// Replaces the trusted senders on the server.
  Future<void> setTrustedSenders(List<String> senders) async {
    final session = await ref.read(syncSessionProvider.future);
    final space = (await Household.db.findFirstRow(session, orderBy: (t) => t.createdAt))?.spaceUuid;
    if (space == null) return;
    await ref.read(serverpodClientProvider).inbox.setTrustedSenders(space, senders);
    ref.invalidate(mailboxProvider);
  }
}
