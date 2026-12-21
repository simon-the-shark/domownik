import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/apartment/apartment.dart";
import "../../features/calendar/calendar.dart";
import "../../features/notes/notes.dart";
import "../../features/today/today.dart";
import "../../features/trips/trips.dart";
import "../apartment/apartment_route.dart";
import "../app_routes.dart";
import "../calendar/calendar_route.dart";
import "../camera/camera_route.dart";
import "../deadlines/deadlines_route.dart";
import "../expenses/settlement_route.dart";
import "../medicine/medicine_route.dart";
import "../notes/note_route.dart";
import "../recipes/recipes_route.dart";
import "../reports/report_route.dart";
import "../search/search_route.dart";
import "../shopping/shopping_route.dart";
import "../trips/trip_route.dart";

class TodayRoute extends GoRouteData with $TodayRoute {
  const TodayRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => TodayScreen(
    onOpenRecipes: () => const RecipesRoute().go(context),
    onOpenDeadlines: () => const DeadlinesRoute().go(context),
    onOpenMedicine: () => const MedicineRoute().go(context),
    onOpenShopping: () => const ShoppingRoute().go(context),
    onOpenSettlement: () => const SettlementRoute().go(context),
    onOpenReport: () => const ReportRoute().go(context),
    onOpenSearch: () => const SearchRoute().go(context),
    onCamera: () => const CameraRoute().push<void>(context),
    calendarSlot: TodayCalendar(onOpenCalendar: () => const CalendarRoute().go(context)),
    tripSlot: UpcomingTripCard(onOpenTrip: (id) => TripRoute(id: id).go(context)),
    apartmentSlot: ApartmentCard(onOpen: () => const ApartmentRoute().go(context)),
    notesSlot: TodayNotes(onOpenNote: (id) => NoteRoute(id: id).go(context)),
  );
}
