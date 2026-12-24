import "dart:typed_data";

import "package:serverpod/serverpod.dart";
import "package:serverpod_auth_idp_server/providers/email.dart" as email_idp;
import "package:serverpod_auth_idp_server/providers/google.dart" as google_idp;
import "package:serverpod_offline_sync_server/serverpod_offline_sync_server.dart";

import "../ai/ai_model.dart";
import "../ai/daily_limit.dart";
import "../attachments/attachment_storage.dart";
import "../core/household_access.dart";
import "../generated/protocol.dart";
import "mail_ai_review.dart";
import "mail_classifier.dart";
import "mail_config.dart";
import "mail_reader.dart";

enum DeliveryResult { delivered, duplicate, noMailbox, senderRejected, tooLarge, unreadable }

/// A household an e-mail goes to, and the member it is written as.
typedef MailRoute = ({UuidValue space, UuidValue writer});

/// The households that take the e-mail with this [envelope]; with none, `refusal` says why.
///
/// Only your own account addresses and the trusted senders get through (an entry like `@pge.pl` trusts a whole
/// domain), and only when the mailbox host confirmed the From address (DMARC / DKIM / SPF), so a forged From does not.
/// The headers are enough for that: what a stranger sends is never downloaded nor read.
Future<({List<MailRoute> routes, DeliveryResult refusal})> routeMail(
  Session session,
  MailEnvelope envelope,
  MailConfig config,
) async {
  final codes = envelope.recipients.map(config.codeOf).nonNulls.toSet();
  final mailboxes = codes.isEmpty
      ? const <HouseholdMailbox>[]
      : await HouseholdMailbox.db.find(session, where: (t) => t.code.inSet(codes));
  final routes = <MailRoute>[];
  var refusal = DeliveryResult.noMailbox;
  for (final mailbox in mailboxes) {
    final members = await session.offlineSync.spaces.members(mailbox.spaceUuid);
    final writer = pickWriter(members, preferred: mailbox.ownerUserId);
    if (writer == null) continue;
    final allowed = {...await memberAddresses(session, members.keys.toSet()), ...mailbox.trustedSenders};
    if (isAllowedSender(envelope.senderAddress, allowed) &&
        (envelope.senderAuthenticated || !config.requireSenderAuth)) {
      routes.add((space: mailbox.spaceUuid, writer: writer));
    } else {
      refusal = DeliveryResult.senderRejected;
    }
  }
  return (routes: routes, refusal: refusal);
}

/// Puts one e-mail into "Do przejrzenia" of the households in [routes] (see [routeMail]).
///
/// Files go to private storage first, then the [InboxDocument] and its [Attachment] rows are written into the household
/// space as one of its members, so the phones get them on their next sync. [ai] checks what the rules read, unless the
/// household used up its [aiLimit] today.
Future<DeliveryResult> deliverMail(
  Session session,
  MailParts mail,
  List<MailRoute> routes, {
  required DailyLimit aiLimit,
  AiModel? ai,
}) async {
  // On a retry some of them may have it already.
  final waiting = [
    for (final route in routes)
      if (!await _isDelivered(session, mail, route)) route,
  ];
  if (waiting.isEmpty) return DeliveryResult.duplicate;

  final rules = classifyMail(
    senderName: mail.senderName,
    senderAddress: mail.senderAddress,
    subject: mail.subject,
    text: mail.text,
    fileNames: [for (final file in mail.files) file.name],
    sentAt: mail.sentAt,
  );
  final proposal = await refineProposal(
    ai != null && aiLimit.take(waiting.first.space.uuid, DateTime.now()) ? ai : null,
    mail,
    rules,
    onError: (error, stackTrace) => session.log(
      "Household e-mail: the model failed, keeping the rules' proposal",
      level: LogLevel.warning,
      exception: error,
      stackTrace: stackTrace,
    ),
  );
  for (final route in waiting) {
    await _deliverTo(session, mail, proposal, route);
  }
  return DeliveryResult.delivered;
}

Future<void> _deliverTo(Session session, MailParts mail, InboxProposal proposal, MailRoute route) async {
  final attachments = [for (final file in mail.files) _attachment(file, route.space)];
  try {
    for (final (index, file) in mail.files.indexed) {
      await session.storage.storeFile(
        storageId: attachmentStorageId,
        path: attachments[index].storagePath,
        byteData: ByteData.sublistView(file.bytes),
      );
    }
    await _insertDocument(session, mail, proposal, attachments, route);
  } on Object {
    // The next try delivers the message again under new names, so these files would never be used.
    await _deleteFiles(session, attachments);
    rethrow;
  }
}

/// Whether the household of [route] has this message already.
Future<bool> _isDelivered(Session session, MailParts mail, MailRoute route) =>
    session.db.transactionForUser(route.writer, (transaction) async {
      final count = await InboxDocument.db.count(
        session,
        // The writer may be in other households, too: a message sent to two of them is delivered to both.
        where: (t) => t.messageId.equals(mail.messageId) & t.spaceEquals(route.space),
        transaction: transaction,
      );
      return count > 0;
    }, spaceId: route.space);

/// The row of [file], not tied to its document yet.
Attachment _attachment(MailFile file, UuidValue space) {
  final id = const Uuid().v7obj();
  final now = DateTime.now().toUtc();
  return Attachment(
    id: id,
    ownerKind: AttachmentOwner.inbox,
    ownerId: id,
    storagePath: "attachments/${space.uuid}/${id.uuid}.${extensionFor(file.mimeType)}",
    fileName: file.name,
    mimeType: file.mimeType,
    sizeBytes: file.bytes.length,
    uploadedAt: now,
    createdAt: now,
  );
}

Future<void> _insertDocument(
  Session session,
  MailParts mail,
  InboxProposal proposal,
  List<Attachment> attachments,
  MailRoute route,
) {
  final now = DateTime.now().toUtc();
  final document = InboxDocument(
    id: const Uuid().v7obj(),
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
  );
  return session.db.transactionForUser(route.writer, (transaction) async {
    await InboxDocument.db.insertRow(session, document, transaction: transaction);
    if (attachments.isEmpty) return;
    await Attachment.db.insert(session, [
      for (final attachment in attachments) attachment.copyWith(ownerId: document.id),
    ], transaction: transaction);
  }, spaceId: route.space);
}

/// Removes the files of [attachments] that were stored; trouble here must not hide the error that led to it.
Future<void> _deleteFiles(Session session, List<Attachment> attachments) async {
  for (final Attachment(:storagePath) in attachments) {
    try {
      await session.storage.deleteFile(storageId: attachmentStorageId, path: storagePath);
    } on Exception catch (error, stackTrace) {
      session.log(
        "Household e-mail: a file of a failed delivery is left in the storage",
        level: LogLevel.warning,
        exception: error,
        stackTrace: stackTrace,
      );
    }
  }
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
