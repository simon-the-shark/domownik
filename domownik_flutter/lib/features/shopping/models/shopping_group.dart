import "package:domownik_client/domownik_client.dart";
import "package:fast_immutable_collections/fast_immutable_collections.dart";
import "package:freezed_annotation/freezed_annotation.dart";

part "shopping_group.freezed.dart";

/// One product on the list: rows of the same product whose amounts add up (e.g. onion from two recipes) merged into
/// one.
@freezed
abstract class ShoppingGroup with _$ShoppingGroup {
  const factory ShoppingGroup({
    required String name,
    required ShopSection section,
    required IList<ShoppingItem> items,
    double? quantity,
    String? unit,
  }) = _ShoppingGroup;

  const ShoppingGroup._();

  bool get checked => items.every((item) => item.checkedAt != null);

  bool get merged => items.length > 1;
}

@freezed
abstract class ShoppingListView with _$ShoppingListView {
  const factory ShoppingListView({
    @Default(IListConst([])) IList<(ShopSection, IList<ShoppingGroup>)> sections,
    @Default(IListConst([])) IList<ShoppingGroup> checked,
  }) = _ShoppingListView;

  const ShoppingListView._();

  int get toBuyCount => sections.fold(0, (sum, section) => sum + section.$2.length);

  bool get isEmpty => sections.isEmpty && this.checked.isEmpty;
}
