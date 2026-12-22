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
    onOpenRecipes: () => const RecipesRoute().push<void>(context),
    onOpenMedicine: () => const MedicineRoute().push<void>(context),
    onOpenTrips: () => const TripsRoute().push<void>(context),
    onOpenNotes: () => const NotesRoute().push<void>(context),
    onOpenDeadlines: () => const DeadlinesRoute().push<void>(context),
    onOpenCharges: () => const RecurringChargesRoute().push<void>(context),
    onOpenApartment: () => const ApartmentRoute().push<void>(context),
    onOpenReport: () => const ReportRoute().push<void>(context),
    onOpenInbox: () => const InboxRoute().push<void>(context),
    onOpenSettings: () => const SettingsRoute().push<void>(context),
  );
}
