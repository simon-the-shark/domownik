import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../features/apartment/apartment.dart";
import "../features/auth/auth.dart";
import "../features/calendar/calendar.dart";
import "../features/inbox/inbox.dart";
import "../features/more/more.dart";
import "../features/onboarding/onboarding.dart";
import "../features/shopping/shopping.dart";
import "../features/today/today.dart";
import "../i18n/strings.g.dart";
import "../theme/app_icons.dart";
import "../widgets/app_side_bar.dart";
import "../widgets/tab_shell.dart";
import "apartment/apartment_route.dart";
import "calendar/calendar_route.dart";
import "camera/camera_route.dart";
import "deadlines/deadlines_route.dart";
import "expenses/expense_new_route.dart";
import "expenses/expense_route.dart";
import "expenses/expenses_route.dart";
import "expenses/recurring_charges_route.dart";
import "expenses/settlement_route.dart";
import "expenses/split_rules_route.dart";
import "inbox/inbox_route.dart";
import "medicine/diabetyk24_sign_in_route.dart";
import "medicine/medicine_route.dart";
import "more/more_route.dart";
import "notes/note_route.dart";
import "notes/notes_route.dart";
import "recipes/cooking_route.dart";
import "recipes/recipe_edit_route.dart";
import "recipes/recipe_new_route.dart";
import "recipes/recipe_route.dart";
import "recipes/recipes_route.dart";
import "reports/report_route.dart";
import "search/search_route.dart";
import "settings/licenses_route.dart";
import "settings/logs_route.dart";
import "settings/package_license_route.dart";
import "settings/settings_route.dart";
import "shopping/shopping_route.dart";
import "today/today_route.dart";
import "trips/packing_rules_route.dart";
import "trips/trip_route.dart";
import "trips/trips_route.dart";

part "app_routes.g.dart";

/// The navigator above the tab shell, for full-screen routes (cooking mode) that hide the tab bar.
final rootNavigatorKey = GlobalKey<NavigatorState>();

// The URL tree. Top-level routes are declared here; child routes live in their own thin files under routes/ and are
// listed in the `routes:` of their parent's annotation. go_router_builder collects the top-level ones into $appRoutes.

/// The tabs: Dziś, Zakupy, Kalendarz, Wydatki, Więcej, each keeping its own navigation stack.
@TypedStatefulShellRoute<AppShellRoute>(
  branches: [
    TypedStatefulShellBranch<TodayBranch>(
      routes: [
        TypedGoRoute<TodayRoute>(
          path: "/",
          routes: [
            TypedGoRoute<SearchRoute>(path: "search"),
            TypedGoRoute<CameraRoute>(path: "photo"),
          ],
        ),
      ],
    ),
    TypedStatefulShellBranch<ShoppingBranch>(routes: [TypedGoRoute<ShoppingRoute>(path: "/shopping")]),
    TypedStatefulShellBranch<CalendarBranch>(routes: [TypedGoRoute<CalendarRoute>(path: "/calendar")]),
    TypedStatefulShellBranch<ExpensesBranch>(
      routes: [
        TypedGoRoute<ExpensesRoute>(
          path: "/expenses",
          routes: [
            TypedGoRoute<ExpenseNewRoute>(path: "new"),
            TypedGoRoute<RecurringChargesRoute>(path: "charges"),
            TypedGoRoute<SettlementRoute>(path: "settlement"),
            TypedGoRoute<SplitRulesRoute>(path: "ratios"),
            TypedGoRoute<ExpenseRoute>(path: ":id"),
          ],
        ),
      ],
    ),
    TypedStatefulShellBranch<MoreBranch>(
      routes: [
        TypedGoRoute<MoreRoute>(
          path: "/more",
          // The modules live in the More tab; opened from another tab (a Today tile) they are pushed onto that tab.
          routes: [
            TypedGoRoute<DeadlinesRoute>(path: "deadlines"),
            TypedGoRoute<MedicineRoute>(
              path: "medicine",
              routes: [TypedGoRoute<Diabetyk24SignInRoute>(path: "diabetyk24")],
            ),
            TypedGoRoute<TripsRoute>(
              path: "trips",
              routes: [
                TypedGoRoute<PackingRulesRoute>(path: "rules"),
                TypedGoRoute<TripRoute>(path: ":id"),
              ],
            ),
            TypedGoRoute<NotesRoute>(
              path: "notes",
              routes: [TypedGoRoute<NoteRoute>(path: ":id")],
            ),
            TypedGoRoute<ReportRoute>(path: "report"),
            TypedGoRoute<RecipesRoute>(
              path: "recipes",
              routes: [
                TypedGoRoute<RecipeNewRoute>(path: "new"),
                TypedGoRoute<RecipeRoute>(
                  path: ":id",
                  routes: [
                    TypedGoRoute<RecipeEditRoute>(path: "edit"),
                    TypedGoRoute<CookingRoute>(path: "cook"),
                  ],
                ),
              ],
            ),
            TypedGoRoute<ApartmentRoute>(path: "apartment"),
            TypedGoRoute<InboxRoute>(path: "inbox"),
            TypedGoRoute<SettingsRoute>(
              path: "settings",
              routes: [
                TypedGoRoute<LicensesRoute>(
                  path: "licenses",
                  routes: [TypedGoRoute<PackageLicenseRoute>(path: ":name")],
                ),
                TypedGoRoute<LogsRoute>(path: "logs"),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
)
class AppShellRoute extends StatefulShellRouteData {
  const AppShellRoute();

  @override
  Widget builder(BuildContext context, GoRouterState state, StatefulNavigationShell navigationShell) {
    final tabs = context.t.common.tabs;
    return TabShell(
      onBackToFirst: () => navigationShell.goBranch(0),
      items: [
        (icon: AppIcons.house, activeIcon: AppIcons.houseFill, label: tabs.today),
        (icon: AppIcons.basket, activeIcon: AppIcons.basketFill, label: tabs.shopping),
        (icon: AppIcons.calendarBlank, activeIcon: AppIcons.calendarBlankFill, label: tabs.calendar),
        (icon: AppIcons.receipt, activeIcon: AppIcons.receiptFill, label: tabs.expenses),
        (icon: AppIcons.dotsThreeCircle, activeIcon: AppIcons.dotsThreeCircleFill, label: tabs.more),
      ],
      currentIndex: navigationShell.currentIndex,
      onSelect: (index) => navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
      modules: _modules(context, state.uri.path),
      child: navigationShell,
    );
  }

  /// The side bar's modules. Like the tabs they are places to switch between, so they go instead of being pushed.
  List<AppSideBarModule> _modules(BuildContext context, String path) {
    final t = context.t.more.modules;
    AppSideBarModule module(IconData icon, String label, GoRouteData route, {Widget? badge}) => (
      icon: icon,
      label: label,
      active: path == route.location || path.startsWith("${route.location}/"),
      onTap: () => route.go(context),
      badge: badge,
    );
    return [
      module(AppIcons.cookingPot, t.recipes, const RecipesRoute()),
      module(AppIcons.firstAidKit, t.medicine, const MedicineRoute()),
      module(AppIcons.suitcaseRolling, t.trips, const TripsRoute()),
      module(AppIcons.notepad, t.notes, const NotesRoute()),
      module(AppIcons.shieldCheck, t.deadlines, const DeadlinesRoute()),
      module(AppIcons.buildingApartment, t.apartment, const ApartmentRoute()),
      module(AppIcons.chartBar, t.report, const ReportRoute()),
      module(AppIcons.tray, t.inbox, const InboxRoute(), badge: const PendingInboxBadge(short: true)),
      module(AppIcons.gear, t.settings, const SettingsRoute()),
    ];
  }
}

@TypedGoRoute<SignInRoute>(path: "/sign-in")
class SignInRoute extends GoRouteData with $SignInRoute {
  const SignInRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => const SignInScreen();
}

@TypedGoRoute<OnboardingRoute>(path: "/onboarding")
class OnboardingRoute extends GoRouteData with $OnboardingRoute {
  const OnboardingRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => OnboardingScreen(
    onDone: () => const TodayRoute().go(context),
    calendarSlot: const GoogleCalendarCard(),
    cookidooSlot: const CookidooCard(),
    apartmentSlot: const TomojdomCard(),
    mailboxSlot: const MailboxSettingsCard(),
  );
}

/// Board mode: Today full screen, above the tabs, for a tablet on the wall.
@TypedGoRoute<BoardRoute>(path: "/board")
class BoardRoute extends GoRouteData with $BoardRoute {
  const BoardRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => BoardScreen(
    onExit: () => context.canPop() ? context.pop() : const TodayRoute().go(context),
    // go, not push: the tabs may already be under the board, and they can't be on the stack twice.
    onOpenRecipes: () => const RecipesRoute().go(context),
    onOpenDeadlines: () => const DeadlinesRoute().go(context),
    onOpenMedicine: () => const MedicineRoute().go(context),
    onOpenShopping: () => const ShoppingRoute().go(context),
    onOpenSettlement: () => const SettlementRoute().go(context),
    onOpenReport: () => const ReportRoute().go(context),
    calendarSlot: TodayCalendar(onOpenCalendar: () => const CalendarRoute().go(context)),
  );
}

class TodayBranch extends StatefulShellBranchData {
  const TodayBranch();
}

class ShoppingBranch extends StatefulShellBranchData {
  const ShoppingBranch();
}

class CalendarBranch extends StatefulShellBranchData {
  const CalendarBranch();
}

class ExpensesBranch extends StatefulShellBranchData {
  const ExpensesBranch();
}

class MoreBranch extends StatefulShellBranchData {
  const MoreBranch();
}
