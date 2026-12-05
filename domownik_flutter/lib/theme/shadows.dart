// Used by the base widgets in widgets/ (HANDOFF step 3). Remove this line once something imports it.
// ignore_for_file: unused-files, unused-code
import "package:flutter/widgets.dart";

/// Shadows (docs/design/tokens.json → shadow). Only for things that float above the content.
abstract class AppShadows {
  static const floatLight = [
    BoxShadow(color: Color(0x241F2340), offset: Offset(0, 6), blurRadius: 16),
    BoxShadow(color: Color(0x1A1F2340), offset: Offset(0, 1), blurRadius: 3),
  ];
  static const floatDark = [BoxShadow(color: Color(0x80000000), offset: Offset(0, 6), blurRadius: 18)];
  static const sheetLight = [BoxShadow(color: Color(0x1F1F2340), offset: Offset(0, -6), blurRadius: 24)];
  static const sheetDark = [BoxShadow(color: Color(0x8C000000), offset: Offset(0, -6), blurRadius: 24)];
}
