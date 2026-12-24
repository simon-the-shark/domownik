import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../i18n/strings.g.dart";
import "../theme/app_icons.dart";
import "../widgets/empty_state.dart";
import "today/today_route.dart";

/// Fallback for unknown URLs, used as the router's `errorBuilder` instead of go_router's Material default.
Widget buildNotFound(BuildContext context, GoRouterState state) => SafeArea(
  child: Center(
    child: SingleChildScrollView(
      child: EmptyState(
        message: context.t.common.notFound,
        icon: AppIcons.warning,
        actionLabel: context.t.common.goToToday,
        onAction: () => const TodayRoute().go(context),
      ),
    ),
  ),
);
