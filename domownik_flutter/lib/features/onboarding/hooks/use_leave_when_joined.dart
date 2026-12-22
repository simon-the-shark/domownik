import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";

import "../../../providers/household_provider.dart";

/// Calls [onJoined] once the signed-in person is in a household: the code worked, or the household arrived by itself
/// (sync caught up, joined on another phone). Not while [busy]: founding a household goes on to the invitation instead.
void useLeaveWhenJoined(WidgetRef ref, {required bool busy, required VoidCallback onJoined}) {
  final context = useContext();
  final joined = ref.watch(householdStateProvider.select((state) => state.settled?.joined ?? false));
  final leave = joined && !busy;
  useEffect(() {
    if (leave) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) onJoined();
      });
    }
    return null;
  }, [leave]);
}
