import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/more/more.dart";
import "../apartment/apartment_route.dart";
import "../app_routes.dart";
import "../deadlines/deadlines_route.dart";
import "../expenses/recurring_charges_route.dart";
import "../inbox/inbox_route.dart";
import "../medicine/medicine_route.dart";
import "../notes/notes_route.dart";
import "../recipes/recipes_route.dart";
import "../reports/report_route.dart";
import "../settings/settings_route.dart";
import "../trips/trips_route.dart";

class MoreRoute extends GoRouteData with $MoreRoute {
  const MoreRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => MoreScreen(
    onOpenRecipes: () => const RecipesRoute().go(context),
    onOpenMedicine: () => const MedicineRoute().go(context),
    onOpenTrips: () => const TripsRoute().go(context),
    onOpenNotes: () => const NotesRoute().go(context),
    onOpenDeadlines: () => const DeadlinesRoute().go(context),
    onOpenCharges: () => const RecurringChargesRoute().go(context),
    onOpenApartment: () => const ApartmentRoute().go(context),
    onOpenReport: () => const ReportRoute().go(context),
    onOpenInbox: () => const InboxRoute().go(context),
    onOpenSettings: () => const SettingsRoute().go(context),
  );
}
