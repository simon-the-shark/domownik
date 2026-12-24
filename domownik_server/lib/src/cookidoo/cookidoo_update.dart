import "../generated/protocol.dart";

/// What of the app's request Cookidoo's list, as it is now ([items]), still needs.
///
/// Both phones push the same check-offs and hand-added products: a product already waiting there isn't added again, and
/// a check-off of an item that is gone (its recipe was removed) isn't sent, as Cookidoo would refuse all of them.
({List<CookidooChange> changes, List<String> add}) cookidooUpdate(
  List<CookidooItem> items,
  List<CookidooChange> changes,
  List<String> add,
) {
  final byId = {for (final item in items) item.id: item};
  final waiting = {
    for (final item in items)
      if (item.additional && !item.isOwned) _key(item.name),
  };
  return (
    changes: [
      for (final change in changes)
        if (byId[change.id] case final item? when item.isOwned != change.isOwned)
          change.copyWith(additional: item.additional),
    ],
    add: [
      for (final name in add)
        if (waiting.add(_key(name))) name,
    ],
  );
}

String _key(String name) => name.trim().toLowerCase();
