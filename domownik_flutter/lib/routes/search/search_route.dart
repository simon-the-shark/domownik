import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/search/search.dart";
import "../app_routes.dart";
import "../calendar/calendar_route.dart";
import "../deadlines/deadlines_route.dart";
import "../expenses/expense_route.dart";
import "../medicine/medicine_route.dart";
import "../notes/note_route.dart";
import "../recipes/recipe_route.dart";
import "../today/today_route.dart";

class SearchRoute extends GoRouteData with $SearchRoute {
  const SearchRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => SearchScreen(
    onBack: () => context.canPop() ? context.pop() : const TodayRoute().go(context),
    onOpen: (hit) => switch (hit.kind) {
      SearchKind.recipe => RecipeRoute(id: hit.id).push<void>(context),
      SearchKind.medicine => const MedicineRoute().push<void>(context),
      SearchKind.deadline => const DeadlinesRoute().push<void>(context),
      SearchKind.task => const CalendarRoute().go(context),
      SearchKind.expense => ExpenseRoute(id: hit.id).push<void>(context),
      SearchKind.note => NoteRoute(id: hit.id).push<void>(context),
    },
  );
}
