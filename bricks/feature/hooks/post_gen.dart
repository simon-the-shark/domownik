import "package:mason/mason.dart";

void run(HookContext context) {
  final name = context.vars["name"] as String;
  context.logger
    ..info("Next steps for '$name':")
    ..info("  1. Add '$name' to scope-enum in commitlint.yaml")
    ..info("  2. Add TypedGoRoute<…Route> for lib/routes/$name/${name}_route.dart to the tree in lib/routes/app_routes.dart")
    ..info("  3. dart run slang (in domownik_flutter) and melos build_runner")
    ..info("  4. Wire navigation callbacks in lib/routes/$name/${name}_route.dart");
}
