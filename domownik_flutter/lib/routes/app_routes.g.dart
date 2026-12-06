// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_routes.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [$appShellRoute, $signInRoute, $onboardingRoute, $boardRoute];

RouteBase get $appShellRoute => StatefulShellRouteData.$route(
  factory: $AppShellRouteExtension._fromState,
  branches: [
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/',
          hasOverriddenOnExit: false,
          factory: $TodayRoute._fromState,
          routes: [
            GoRouteData.$route(path: 'deadlines', hasOverriddenOnExit: false, factory: $DeadlinesRoute._fromState),
            GoRouteData.$route(path: 'medicine', hasOverriddenOnExit: false, factory: $MedicineRoute._fromState),
            GoRouteData.$route(path: 'report', hasOverriddenOnExit: false, factory: $ReportRoute._fromState),
            GoRouteData.$route(path: 'search', hasOverriddenOnExit: false, factory: $SearchRoute._fromState),
            GoRouteData.$route(
              path: 'photo',
              hasOverriddenOnExit: false,
              parentNavigatorKey: CameraRoute.$parentNavigatorKey,
              factory: $CameraRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'recipes',
              hasOverriddenOnExit: false,
              factory: $RecipesRoute._fromState,
              routes: [
                GoRouteData.$route(path: 'new', hasOverriddenOnExit: false, factory: $RecipeNewRoute._fromState),
                GoRouteData.$route(
                  path: ':id',
                  hasOverriddenOnExit: false,
                  factory: $RecipeRoute._fromState,
                  routes: [
                    GoRouteData.$route(path: 'edit', hasOverriddenOnExit: false, factory: $RecipeEditRoute._fromState),
                    GoRouteData.$route(
                      path: 'cook',
                      hasOverriddenOnExit: false,
                      parentNavigatorKey: CookingRoute.$parentNavigatorKey,
                      factory: $CookingRoute._fromState,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [GoRouteData.$route(path: '/shopping', hasOverriddenOnExit: false, factory: $ShoppingRoute._fromState)],
    ),
    StatefulShellBranchData.$branch(
      routes: [GoRouteData.$route(path: '/calendar', hasOverriddenOnExit: false, factory: $CalendarRoute._fromState)],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/expenses',
          hasOverriddenOnExit: false,
          factory: $ExpensesRoute._fromState,
          routes: [
            GoRouteData.$route(
              path: 'new',
              hasOverriddenOnExit: false,
              parentNavigatorKey: ExpenseNewRoute.$parentNavigatorKey,
              factory: $ExpenseNewRoute._fromState,
            ),
            GoRouteData.$route(path: 'charges', hasOverriddenOnExit: false, factory: $RecurringChargesRoute._fromState),
            GoRouteData.$route(path: 'settlement', hasOverriddenOnExit: false, factory: $SettlementRoute._fromState),
            GoRouteData.$route(path: 'ratios', hasOverriddenOnExit: false, factory: $SplitRulesRoute._fromState),
            GoRouteData.$route(
              path: ':id',
              hasOverriddenOnExit: false,
              parentNavigatorKey: ExpenseRoute.$parentNavigatorKey,
              factory: $ExpenseRoute._fromState,
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/more',
          hasOverriddenOnExit: false,
          factory: $MoreRoute._fromState,
          routes: [
            GoRouteData.$route(path: 'inbox', hasOverriddenOnExit: false, factory: $InboxRoute._fromState),
            GoRouteData.$route(path: 'settings', hasOverriddenOnExit: false, factory: $SettingsRoute._fromState),
          ],
        ),
      ],
    ),
  ],
);

extension $AppShellRouteExtension on AppShellRoute {
  static AppShellRoute _fromState(GoRouterState state) => const AppShellRoute();
}

mixin $TodayRoute on GoRouteData {
  static TodayRoute _fromState(GoRouterState state) => const TodayRoute();

  @override
  String get location => GoRouteData.$location('/');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $DeadlinesRoute on GoRouteData {
  static DeadlinesRoute _fromState(GoRouterState state) => DeadlinesRoute(
    scan: _$convertMapValue('scan', state.uri.queryParameters, _$boolConverter) ?? false,
    inbox: state.uri.queryParameters['inbox'],
  );

  DeadlinesRoute get _self => this as DeadlinesRoute;

  @override
  String get location => GoRouteData.$location(
    '/deadlines',
    queryParams: {
      if (_self.scan != false) 'scan': _self.scan.toString(),
      if (_self.inbox != null) 'inbox': _self.inbox,
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $MedicineRoute on GoRouteData {
  static MedicineRoute _fromState(GoRouterState state) =>
      MedicineRoute(scan: _$convertMapValue('scan', state.uri.queryParameters, _$boolConverter) ?? false);

  MedicineRoute get _self => this as MedicineRoute;

  @override
  String get location =>
      GoRouteData.$location('/medicine', queryParams: {if (_self.scan != false) 'scan': _self.scan.toString()});

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ReportRoute on GoRouteData {
  static ReportRoute _fromState(GoRouterState state) => ReportRoute(month: state.uri.queryParameters['month']);

  ReportRoute get _self => this as ReportRoute;

  @override
  String get location => GoRouteData.$location('/report', queryParams: {if (_self.month != null) 'month': _self.month});

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SearchRoute on GoRouteData {
  static SearchRoute _fromState(GoRouterState state) => const SearchRoute();

  @override
  String get location => GoRouteData.$location('/search');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $CameraRoute on GoRouteData {
  static CameraRoute _fromState(GoRouterState state) => const CameraRoute();

  @override
  String get location => GoRouteData.$location('/photo');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $RecipesRoute on GoRouteData {
  static RecipesRoute _fromState(GoRouterState state) => const RecipesRoute();

  @override
  String get location => GoRouteData.$location('/recipes');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $RecipeNewRoute on GoRouteData {
  static RecipeNewRoute _fromState(GoRouterState state) => RecipeNewRoute(
    url: state.uri.queryParameters['url'],
    scan: _$convertMapValue('scan', state.uri.queryParameters, _$boolConverter) ?? false,
  );

  RecipeNewRoute get _self => this as RecipeNewRoute;

  @override
  String get location => GoRouteData.$location(
    '/recipes/new',
    queryParams: {if (_self.url != null) 'url': _self.url, if (_self.scan != false) 'scan': _self.scan.toString()},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $RecipeRoute on GoRouteData {
  static RecipeRoute _fromState(GoRouterState state) => RecipeRoute(id: state.pathParameters['id']!);

  RecipeRoute get _self => this as RecipeRoute;

  @override
  String get location => GoRouteData.$location('/recipes/${Uri.encodeComponent(_self.id)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $RecipeEditRoute on GoRouteData {
  static RecipeEditRoute _fromState(GoRouterState state) => RecipeEditRoute(id: state.pathParameters['id']!);

  RecipeEditRoute get _self => this as RecipeEditRoute;

  @override
  String get location => GoRouteData.$location('/recipes/${Uri.encodeComponent(_self.id)}/edit');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $CookingRoute on GoRouteData {
  static CookingRoute _fromState(GoRouterState state) => CookingRoute(
    id: state.pathParameters['id']!,
    servings: _$convertMapValue('servings', state.uri.queryParameters, int.tryParse),
  );

  CookingRoute get _self => this as CookingRoute;

  @override
  String get location => GoRouteData.$location(
    '/recipes/${Uri.encodeComponent(_self.id)}/cook',
    queryParams: {if (_self.servings != null) 'servings': _self.servings!.toString()},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ShoppingRoute on GoRouteData {
  static ShoppingRoute _fromState(GoRouterState state) => ShoppingRoute(add: state.uri.queryParameters['add']);

  ShoppingRoute get _self => this as ShoppingRoute;

  @override
  String get location => GoRouteData.$location('/shopping', queryParams: {if (_self.add != null) 'add': _self.add});

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $CalendarRoute on GoRouteData {
  static CalendarRoute _fromState(GoRouterState state) => const CalendarRoute();

  @override
  String get location => GoRouteData.$location('/calendar');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ExpensesRoute on GoRouteData {
  static ExpensesRoute _fromState(GoRouterState state) => const ExpensesRoute();

  @override
  String get location => GoRouteData.$location('/expenses');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ExpenseNewRoute on GoRouteData {
  static ExpenseNewRoute _fromState(GoRouterState state) => ExpenseNewRoute(
    store: state.uri.queryParameters['store'],
    scan: _$convertMapValue('scan', state.uri.queryParameters, _$boolConverter) ?? false,
    inbox: state.uri.queryParameters['inbox'],
  );

  ExpenseNewRoute get _self => this as ExpenseNewRoute;

  @override
  String get location => GoRouteData.$location(
    '/expenses/new',
    queryParams: {
      if (_self.store != null) 'store': _self.store,
      if (_self.scan != false) 'scan': _self.scan.toString(),
      if (_self.inbox != null) 'inbox': _self.inbox,
    },
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $RecurringChargesRoute on GoRouteData {
  static RecurringChargesRoute _fromState(GoRouterState state) => const RecurringChargesRoute();

  @override
  String get location => GoRouteData.$location('/expenses/charges');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettlementRoute on GoRouteData {
  static SettlementRoute _fromState(GoRouterState state) => SettlementRoute(month: state.uri.queryParameters['month']);

  SettlementRoute get _self => this as SettlementRoute;

  @override
  String get location =>
      GoRouteData.$location('/expenses/settlement', queryParams: {if (_self.month != null) 'month': _self.month});

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SplitRulesRoute on GoRouteData {
  static SplitRulesRoute _fromState(GoRouterState state) => const SplitRulesRoute();

  @override
  String get location => GoRouteData.$location('/expenses/ratios');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ExpenseRoute on GoRouteData {
  static ExpenseRoute _fromState(GoRouterState state) => ExpenseRoute(id: state.pathParameters['id']!);

  ExpenseRoute get _self => this as ExpenseRoute;

  @override
  String get location => GoRouteData.$location('/expenses/${Uri.encodeComponent(_self.id)}');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $MoreRoute on GoRouteData {
  static MoreRoute _fromState(GoRouterState state) => const MoreRoute();

  @override
  String get location => GoRouteData.$location('/more');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $InboxRoute on GoRouteData {
  static InboxRoute _fromState(GoRouterState state) => const InboxRoute();

  @override
  String get location => GoRouteData.$location('/more/inbox');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingsRoute on GoRouteData {
  static SettingsRoute _fromState(GoRouterState state) => const SettingsRoute();

  @override
  String get location => GoRouteData.$location('/more/settings');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

T? _$convertMapValue<T>(String key, Map<String, String> map, T? Function(String) converter) {
  final value = map[key];
  return value == null ? null : converter(value);
}

bool _$boolConverter(String value) {
  switch (value) {
    case 'true':
      return true;
    case 'false':
      return false;
    default:
      throw UnsupportedError('Cannot convert "$value" into a bool.');
  }
}

RouteBase get $signInRoute =>
    GoRouteData.$route(path: '/sign-in', hasOverriddenOnExit: false, factory: $SignInRoute._fromState);

mixin $SignInRoute on GoRouteData {
  static SignInRoute _fromState(GoRouterState state) => const SignInRoute();

  @override
  String get location => GoRouteData.$location('/sign-in');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $onboardingRoute =>
    GoRouteData.$route(path: '/onboarding', hasOverriddenOnExit: false, factory: $OnboardingRoute._fromState);

mixin $OnboardingRoute on GoRouteData {
  static OnboardingRoute _fromState(GoRouterState state) => const OnboardingRoute();

  @override
  String get location => GoRouteData.$location('/onboarding');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $boardRoute =>
    GoRouteData.$route(path: '/board', hasOverriddenOnExit: false, factory: $BoardRoute._fromState);

mixin $BoardRoute on GoRouteData {
  static BoardRoute _fromState(GoRouterState state) => const BoardRoute();

  @override
  String get location => GoRouteData.$location('/board');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) => context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}
