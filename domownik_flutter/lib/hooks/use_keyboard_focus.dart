import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";

/// A focus node for a tappable element that Tab reaches only when a keyboard or a mouse is in use. With touch it is
/// skipped, so "next" on the on-screen keyboard goes from one text field straight to the next.
FocusNode useKeyboardFocusNode() {
  final node = useFocusNode();
  useEffect(() {
    void update(FocusHighlightMode mode) => node.skipTraversal = mode == FocusHighlightMode.touch;
    final manager = FocusManager.instance..addHighlightModeListener(update);
    update(manager.highlightMode);
    return () => manager.removeHighlightModeListener(update);
  }, [node]);
  return node;
}
