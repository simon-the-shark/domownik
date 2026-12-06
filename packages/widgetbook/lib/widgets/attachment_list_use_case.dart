import "package:domownik/widgets/attachment_list.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: AttachmentList)
Widget buildAttachmentListUseCase(BuildContext context) => Padding(
  padding: const EdgeInsets.all(24),
  child: AttachmentList(
    names: const ["paragon.jpg", "polisa.pdf"],
    onAddPhoto: () {},
    onAddFile: () {},
    onOpen: (_) {},
    onRemove: (_) {},
  ),
);
