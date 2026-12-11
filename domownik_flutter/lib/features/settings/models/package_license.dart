import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "package_license.freezed.dart";

/// A bundled package and the texts of its licenses.
@freezed
abstract class PackageLicense with _$PackageLicense {
  const factory PackageLicense({required String name, required IList<String> texts}) = _PackageLicense;
}
