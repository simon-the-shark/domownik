import "dart:typed_data";

import "package:domownik/config/spacing_config.dart";
import "package:domownik/i18n/strings.g.dart";
import "package:domownik/providers/attachments_provider.dart";
import "package:domownik/theme/app_icons.dart";
import "package:domownik/widgets/attachment_photo.dart";
import "package:domownik/widgets/photo_viewer.dart";
import "package:domownik/widgets/record_attachments.dart";
import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:spot/spot.dart";

import "../testing/png_photo.dart";
import "../testing/pump_app.dart";

/// Every file is the same small photo, once [photo] is there.
class _PhotoWriter extends AttachmentWriter {
  _PhotoWriter(this.photo);

  Uint8List? photo;

  @override
  Future<Uint8List?> load(Attachment row) async => photo;
}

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

  group("photos shown in place", () {
    final owner = const Uuid().v7obj();
    Attachment photo({DateTime? uploadedAt}) => Attachment(
      id: const Uuid().v7obj(),
      ownerKind: AttachmentOwner.note,
      ownerId: owner,
      storagePath: "space/a.png",
      fileName: "plan.png",
      mimeType: "image/png",
      sizeBytes: 3,
      uploadedAt: uploadedAt,
      createdAt: DateTime.utc(2026, 12),
    );

    Future<void> pump(WidgetTester tester, Attachment row, _PhotoWriter writer) => pumpApp(
      tester,
      SingleChildScrollView(
        child: RecordAttachments(
          kind: AttachmentOwner.note,
          ownerId: owner,
          showPhotos: true,
          pending: const [],
          onAddPending: (_) {},
          onRemovePending: (_) {},
        ),
      ),
      overrides: [
        recordAttachmentsProvider(owner.uuid).overrideWith((ref) => Stream.value([row].lock)),
        attachmentWriterProvider.overrideWith(() => writer),
      ],
    );

    Future<void> settle(WidgetTester tester) async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets("are visible at once, and a tap opens them over the whole screen", (tester) async {
      final bytes = (await tester.runAsync(() => pngPhoto(300, 400)))!.bytes;
      await pump(tester, photo(uploadedAt: DateTime.utc(2026, 12)), _PhotoWriter(bytes));
      await settle(tester);
      spot<AttachmentPhoto>().spot<Image>().existsOnce();
      expect(tester.getSize(find.byType(Image)).height, greaterThan(AppSizes.photoLoading));
      spotText("plan.png").doesNotExist();

      await act.tap(spot<AttachmentPhoto>().spot<Image>());
      await settle(tester);
      spot<PhotoViewer>().spot<Image>().existsOnce();
      await act.tap(spot<PhotoViewer>().spotIcon(AppIcons.x));
      await settle(tester);
      spot<PhotoViewer>().doesNotExist();
    });

    testWidgets("say so while the other phone is still sending them", (tester) async {
      await pump(tester, photo(), _PhotoWriter(null));
      await settle(tester);
      spotText(t.common.attachments.stillSending).existsOnce();
    });
  });
}
