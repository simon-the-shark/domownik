import "dart:typed_data";

import "package:serverpod/serverpod.dart";
import "package:serverpod_auth_idp_server/providers/email.dart" as email_idp;
import "package:serverpod_auth_idp_server/providers/google.dart" as google_idp;
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../ai/ai_model.dart";
import "../attachments/attachment_storage.dart";
import "../generated/protocol.dart";
import "mail_ai_review.dart";
import "mail_classifier.dart";
import "mail_config.dart";
import "mail_reader.dart";

enum DeliveryResult { delivered, duplicate, noMailbox, senderRejected, unreadable }

/// Puts one e-mail into "Do przejrzenia" of the household it was addressed to.
///
/// Only your own account addresses and the trusted senders get through (an entry like `@pge.pl` trusts a whole
/// domain), and only when the mailbox host confirmed the From address (DMARC / DKIM / SPF), so a forged From does
/// not. Files go to private storage first, then the [InboxDocument] and its [Attachment] rows are written into
/// the household space as one of its members, so both phones get them on their next sync.
Future<DeliveryResult> deliverMail(Session session, MailParts mail, MailConfig config, {AiModel? ai}) async {
  final codes = mail.recipients.map(config.codeOf).nonNulls.toSet();
  if (codes.isEmpty) return DeliveryResult.noMailbox;
  final mailbox = await HouseholdMailbox.db.findFirstRow(session, where: (t) => t.code.inSet(codes));
  if (mailbox == null) return DeliveryResult.noMailbox;

  final members = await session.offlineSync.spaces.members(mailbox.spaceUuid);
  final writers = [
    for (final MapEntry(:key, :value) in members.entries)
      if (value == OfflineSyncSpaceRole.readWrite) key,
  ];
  if (writers.isEmpty) return DeliveryResult.noMailbox;
  final allowed = {...await memberAddresses(session, members.keys.toSet()), ...mailbox.trustedSenders};
  if (!isAllowedSender(mail.senderAddress, allowed)) return DeliveryResult.senderRejected;
  if (config.requireSenderAuth && !mail.senderAuthenticated) return DeliveryResult.senderRejected;

  final writer = writers.contains(mailbox.ownerUserId) ? mailbox.ownerUserId : writers.first;
  final db = session.db as OfflineSyncDatabase;
  final already = await db.transactionForUser(
    writer,
    (transaction) =>
        InboxDocument.db.count(session, where: (t) => t.messageId.equals(mail.messageId), transaction: transaction),
    spaceId: mailbox.spaceUuid,
  );
  if (already > 0) return DeliveryResult.duplicate;

  final rules = classifyMail(
    senderName: mail.senderName,
    senderAddress: mail.senderAddress,
    subject: mail.subject,
    text: mail.text,
    fileNames: [for (final file in mail.files) file.name],
    sentAt: mail.sentAt,
  );
  final proposal = await refineProposal(
    ai,
    mail,
    rules,
    onError: (error, stackTrace) => session.log(
      "Household e-mail: the model failed, keeping the rules' proposal",
      level: LogLevel.warning,
      exception: error,
      stackTrace: stackTrace,
    ),
  );
  final now = DateTime.now().toUtc();
  final documentId = const Uuid().v7obj();
  final attachments = <Attachment>[];
  for (final file in mail.files) {
    final id = const Uuid().v7obj();
    final path = "attachments/${mailbox.spaceUuid.uuid}/${id.uuid}.${extensionFor(file.mimeType)}";
    await session.storage.storeFile(
      storageId: attachmentStorageId,
      path: path,
      byteData: ByteData.sublistView(file.bytes),
    );
    attachments.add(
      Attachment(
        id: id,
        ownerKind: AttachmentOwner.inbox,
        ownerId: documentId,
        storagePath: path,
        fileName: file.name,
        mimeType: file.mimeType,
        sizeBytes: file.bytes.length,
        uploadedAt: now,
        createdAt: now,
      ),
    );
  }

  await db.transactionForUser(writer, (transaction) async {
    await InboxDocument.db.insertRow(
      session,
      InboxDocument(
        id: documentId,
        kind: proposal.kind,
        status: InboxStatus.pending,
        sender: mail.senderName.isEmpty ? mail.senderAddress : "${mail.senderName} <${mail.senderAddress}>",
        subject: mail.subject,
        receivedAt: mail.sentAt ?? now,
        bodyText: mail.text.isEmpty ? null : mail.text,
        title: proposal.title,
        amount: proposal.amount,
        currency: proposal.currency,
        dueOn: proposal.dueOn,
        issuedOn: proposal.issuedOn,
        category: proposal.category,
        deadlineType: proposal.deadlineType,
        messageId: mail.messageId,
        createdAt: now,
      ),
      transaction: transaction,
    );
    if (attachments.isNotEmpty) await Attachment.db.insert(session, attachments, transaction: transaction);
  }, spaceId: mailbox.spaceUuid);
  return DeliveryResult.delivered;
}

/// The e-mail addresses of [users]' accounts (e-mail and Google sign-in), lowercase.
Future<Set<String>> memberAddresses(Session session, Set<UuidValue> users) async {
  if (users.isEmpty) return {};
  final emails = await email_idp.EmailAccount.db.find(session, where: (t) => t.authUserId.inSet(users));
  final googles = await google_idp.GoogleAccount.db.find(session, where: (t) => t.authUserId.inSet(users));
  return {
    for (final account in emails) account.email.toLowerCase(),
    for (final account in googles) account.email.toLowerCase(),
  };
}

/// Whether [sender] is one of [allowed] addresses or in one of its `@domain` entries.
bool isAllowedSender(String sender, Iterable<String> allowed) {
  final address = sender.toLowerCase().trim();
  if (address.isEmpty) return false;
  for (final entry in allowed) {
    final rule = entry.toLowerCase().trim();
    if (rule.isEmpty) continue;
    if (rule.startsWith("@") ? address.endsWith(rule) : address == rule) return true;
  }
  return false;
}

String extensionFor(String mimeType) => switch (mimeType) {
  "application/pdf" => "pdf",
  "image/png" => "png",
  "image/heic" => "heic",
  "image/webp" => "webp",
  _ => "jpg",
};
