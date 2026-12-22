import "package:domownik/theme/app_icons.dart";
import "package:domownik/theme/theme_context.dart";
import "package:domownik/widgets/app_shapes.dart";
import "package:domownik/widgets/app_text_field.dart";
import "package:domownik/widgets/card_header.dart";
import "package:domownik/widgets/date_chip_field.dart";
import "package:domownik/widgets/member_picker.dart";
import "package:domownik/widgets/pressable.dart";
import "package:domownik/widgets/reactive_app_text_field.dart";
import "package:domownik/widgets/record_attachments.dart";
import "package:domownik/widgets/section_label.dart";
import "package:domownik/widgets/sliver_error_view.dart";
import "package:domownik_client/domownik_client.dart";
import "package:flutter/widgets.dart";
import "package:reactive_forms/reactive_forms.dart";
import "package:widgetbook/widgetbook.dart";
import "package:widgetbook_annotation/widgetbook_annotation.dart" as widgetbook;

@widgetbook.UseCase(name: "Default", type: AppTextField)
Widget buildAppTextFieldUseCase(BuildContext context) => Center(
  child: AppTextField(
    controller: TextEditingController(),
    label: context.knobs.stringOrNull(label: "label", initialValue: "Nazwa"),
    hint: context.knobs.stringOrNull(label: "hint", initialValue: "np. mleko"),
    onSubmitted: (_) {},
  ),
);

@widgetbook.UseCase(name: "Default", type: ReactiveAppTextField)
Widget buildReactiveAppTextFieldUseCase(BuildContext context) => Center(
  child: ReactiveAppTextField<String>(
    formControl: FormControl<String>(validators: [Validators.required]),
    label: context.knobs.string(label: "label", initialValue: "Kwota"),
    hint: context.knobs.stringOrNull(label: "hint", initialValue: "0,00"),
  ),
);

@widgetbook.UseCase(name: "Default", type: Pressable)
Widget buildPressableUseCase(BuildContext context) => Center(
  child: Pressable(
    onTap: context.knobs.boolean(label: "enabled", initialValue: true) ? () {} : null,
    shape: AppShapes.rounded(8),
    semanticLabel: "Pressable",
    child: Text("Naciśnij", style: context.typo.body),
  ),
);

@widgetbook.UseCase(name: "Default", type: RecordAttachments)
Widget buildRecordAttachmentsUseCase(BuildContext context) => Center(
  child: RecordAttachments(
    kind: AttachmentOwner.expense,
    pending: const [],
    anyFile: context.knobs.boolean(label: "anyFile"),
    onAddPending: (_) {},
    onRemovePending: (_) {},
  ),
);

@widgetbook.UseCase(name: "Default", type: DateChipField)
Widget buildDateChipFieldUseCase(BuildContext context) => Center(
  child: DateChipField(
    label: context.knobs.string(label: "label", initialValue: "Termin"),
    day: context.knobs.dateTimeOrNull(
      label: "day",
      start: DateTime(2026),
      end: DateTime(2028),
      initialValue: DateTime(2026, 12, 24),
    ),
    relative: context.knobs.boolean(label: "relative"),
    onChanged: context.knobs.boolean(label: "editable", initialValue: true) ? (_) {} : null,
    onClear: context.knobs.boolean(label: "optional") ? () {} : null,
  ),
);

@widgetbook.UseCase(name: "Default", type: MemberPicker)
Widget buildMemberPickerUseCase(BuildContext context) => Center(
  child: MemberPicker(
    household: null,
    selected: null,
    onSelected: (_) {},
    shared: context.knobs.boolean(label: "home") ? (label: "Dom", icon: AppIcons.house) : null,
  ),
);

@widgetbook.UseCase(name: "Default", type: SectionLabel)
Widget buildSectionLabelUseCase(BuildContext context) => Center(
  child: SectionLabel(context.knobs.string(label: "text", initialValue: "Elektronika")),
);

@widgetbook.UseCase(name: "Default", type: CardHeader)
Widget buildCardHeaderUseCase(BuildContext context) => Center(
  child: CardHeader(
    icon: AppIcons.sparkle,
    title: context.knobs.string(label: "title", initialValue: "Asystent"),
    trailing: context.knobs.boolean(label: "trailing") ? Text("3", style: context.typo.secondary) : null,
  ),
);

@widgetbook.UseCase(name: "Default", type: SliverErrorView)
Widget buildSliverErrorViewUseCase(BuildContext context) => CustomScrollView(
  slivers: [
    SliverErrorView(
      Exception(context.knobs.string(label: "error", initialValue: "Brak połączenia")),
      stackTrace: StackTrace.empty,
    ),
  ],
);
