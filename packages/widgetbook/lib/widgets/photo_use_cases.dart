import "dart:convert";

import "package:domownik/widgets/photo_problem.dart";
import "package:domownik/widgets/photo_viewer.dart";
import "package:flutter/widgets.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

/// One pixel, stretched to the size it is shown in.
final _pixel = base64Decode(
  "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==",
);

@widgetbook.UseCase(name: "Default", type: PhotoProblem)
Widget buildPhotoProblemUseCase(BuildContext context) => Center(
  child: PhotoProblem(
    message: context.knobs.string(label: "message", initialValue: "Nie udało się pobrać pliku."),
    onTap: context.knobs.boolean(label: "retry", initialValue: true) ? () {} : null,
  ),
);

@widgetbook.UseCase(name: "Default", type: PhotoViewer)
Widget buildPhotoViewerUseCase(BuildContext context) =>
    PhotoViewer(bytes: _pixel, name: "plan.png", mimeType: "image/png");
