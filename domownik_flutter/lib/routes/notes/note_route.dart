import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/notes/notes.dart";
import "../app_routes.dart";
import "notes_route.dart";

class NoteRoute extends GoRouteData with $NoteRoute {
  const NoteRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      NoteScreen(id: id, onBack: () => context.canPop() ? context.pop() : const NotesRoute().go(context));
}
