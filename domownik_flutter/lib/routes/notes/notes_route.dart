import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/notes/notes.dart";
import "../app_routes.dart";
import "../more/more_route.dart";
import "note_route.dart";

class NotesRoute extends GoRouteData with $NotesRoute {
  const NotesRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => NotesScreen(
    onBack: () => context.canPop() ? context.pop() : const MoreRoute().go(context),
    onOpenNote: (id) => NoteRoute(id: id).push<void>(context),
  );
}
