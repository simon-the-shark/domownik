import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "deadline_category_info.freezed.dart";

/// A deadline category as the household sees it: a built-in one ([kind] set) with the household's changes applied,
/// or one the household added ([id] set).
@freezed
abstract class DeadlineCategoryInfo with _$DeadlineCategoryInfo {
  const factory DeadlineCategoryInfo({
    required String name,

    /// Key in `deadlineCategoryIcons`.
    required String icon,
    required IList<int> daysBefore,

    /// The built-in category; null for one the household added.
    DeadlineType? kind,

    /// The household's own category; null for a built-in one.
    UuidValue? id,

    /// The stored row: the household's changes to a built-in category (null while there are none) or its own one.
    DeadlineCategory? row,
    @Default(false) bool hidden,
  }) = _DeadlineCategoryInfo;

  const DeadlineCategoryInfo._();

  /// "Inne" catches deadlines whose category is gone, so it can be renamed but never removed.
  bool get removable => kind != DeadlineType.other;

  /// The type stored on a deadline of this category.
  DeadlineType get type => kind ?? DeadlineType.other;

  bool isSameAs(DeadlineCategoryInfo other) => kind == other.kind && id == other.id;
}
