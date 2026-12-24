import "dart:typed_data";

import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/attachments_provider.dart";
import "package:domownik/widgets/record_attachments.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../testing/pump_app.dart";

/// Not on this phone, and no internet to download it.
class _OfflineWriter extends AttachmentWriter {
  @override
  Future<Uint8List?> load(Attachment row) async => null;
}

void main() {
  testWidgets("a file that can't be downloaded says so instead of doing nothing", (tester) async {
    final owner = const Uuid().v7obj();
    final file = Attachment(
      ownerKind: AttachmentOwner.deadline,
      ownerId: owner,
      storagePath: "space/file.pdf",
      fileName: "polisa.pdf",
      mimeType: "application/pdf",
      sizeBytes: 3,
      createdAt: DateTime.utc(2026, 12),
    );
    await pumpApp(
      tester,
      RecordAttachments(
        kind: AttachmentOwner.deadline,
        ownerId: owner,
        pending: const [],
        onAddPending: (_) {},
        onRemovePending: (_) {},
      ),
      overrides: [
        recordAttachmentsProvider(owner.uuid).overrideWith((ref) => Stream.value([file].lock)),
        attachmentWriterProvider.overrideWith(_OfflineWriter.new),
      ],
    );
    await tester.pumpAndSettle();
    await act.tap(spotText("polisa.pdf"));
    await tester.pumpAndSettle();
    spotText(t.common.attachments.downloadFailed).existsOnce();
    await tester.pump(const Duration(seconds: 6));
  });
}
