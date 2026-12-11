import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:flutter/foundation.dart";
import "package:riverpod_annotation/riverpod_annotation.dart";

import "../models/package_license.dart";

part "licenses_provider.g.dart";

/// The licenses of every package bundled in the app (Flutter's [LicenseRegistry]), one entry per package,
/// sorted by name. A license shared by several packages is listed under each of them.
@riverpod
Future<IList<PackageLicense>> licenses(Ref ref) async {
  final byPackage = <String, List<String>>{};
  await for (final entry in LicenseRegistry.licenses) {
    final text = entry.paragraphs.map((paragraph) => paragraph.text).join("\n\n");
    for (final package in entry.packages) {
      byPackage.putIfAbsent(package, () => []).add(text);
    }
  }
  final names = byPackage.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return [for (final name in names) PackageLicense(name: name, texts: byPackage[name]!.lock)].lock;
}

/// One package's licenses, or null when no such package is bundled.
@riverpod
Future<PackageLicense?> packageLicense(Ref ref, String name) async {
  final all = await ref.watch(licensesProvider.future);
  return all.where((license) => license.name == name).firstOrNull;
}
