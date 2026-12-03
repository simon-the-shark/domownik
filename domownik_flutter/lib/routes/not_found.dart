import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../i18n/strings.g.dart";

/// Fallback for unknown URLs, used as the router's `errorBuilder` instead of go_router's Material default.
Widget buildNotFound(BuildContext context, GoRouterState state) => Center(child: Text(context.t.common.notFound));
