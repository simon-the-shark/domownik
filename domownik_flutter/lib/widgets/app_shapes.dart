import "package:flutter/widgets.dart";

/// Superellipse corners, the same soft shape on every platform.
abstract class AppShapes {
  static RoundedSuperellipseBorder rounded(double radius, {BorderSide side = BorderSide.none}) =>
      RoundedSuperellipseBorder(borderRadius: BorderRadius.circular(radius), side: side);

  static RoundedSuperellipseBorder top(double radius) =>
      RoundedSuperellipseBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(radius)));

  static const pill = StadiumBorder();
}
