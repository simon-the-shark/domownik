# AGENTS.md

Guidance for AI coding agents (Claude Code, Cursor, Codex, …) working in this repository. Read this whole file before making changes. When something here conflicts with a generic "best practice", follow this file.

## Project at a glance

- **Client:** Flutter app (iOS, Android, Web; desktop is best-effort).
- **Backend:** Serverpod 4 (`domownik_server`, `domownik_client`, `domownik_flutter`).
- **Data model:** offline-first. The UI only ever reads and writes the local SQLite database on the device. The network is a background concern handled by `serverpod_offline_sync`.
- **Architecture:** feature-based, modelled on [bulletproof-react](https://github.com/alan2207/bulletproof-react): self-contained features, shared code below them, the `app/` layer on top composing everything.
- **State:** `flutter_hooks` for local (widget) state, Riverpod 3 with code generation for global / shared / async state.
- **Navigation:** `go_router` with typed routes from `go_router_builder`: the URL tree is declared once in `lib/routes/app_routes.dart`, one thin route file per screen.
- **Immutability:** `freezed` + `fast_immutable_collections`.
- **Lints:** `solvro_config` + `riverpod_lint`. `dart analyze --fatal-infos` must be clean. `solvro_config` also bundles `dart_code_linter` (unused files/code, unnecessary nullable parameters, metrics: `melos metrics`) and `dependency_validator` (`melos deps`); don't add either to a `pubspec.yaml` directly.
- **Product spec:** the Domownik v1 specification in `docs/spec-v1.md` (recipes, shopping + Cookidoo, medicine, calendar + tasks, deadlines, expenses, settlement). Domain names: `taxonomy.md`. Look & feel: `docs/design/`.

## Golden rules

1. **Local first, always.** Never make a widget wait on a network call to show or save user data. Write to the local session, return immediately, let sync push it later.
2. **Unidirectional imports:** shared → features → app/routes. Features never import other features and never import `routes/`.
3. **Local state in hooks, global state in Riverpod.** Don't put ephemeral UI state in a provider, don't put shared data in a hook.
4. **Never hand-edit generated code** (`*.g.dart`, `*.freezed.dart`, `*.gform.dart`, i18n output, `lib/gen/**`, Serverpod `generated/` folders, client `lib/migrations/`).
5. **No hardcoded user-facing strings, colors or magic numbers.** Strings → translations, colors → theme, sizes/durations → a `*Config` class.
6. **Run the checks** (see Commands) before declaring a task done.

## Project structure

### How bulletproof-react maps to Flutter

| bulletproof-react | here | why |
| --- | --- | --- |
| `app/` (providers, router) | `app/` | bootstrap, root widget, root `ProviderScope` |
| `app/routes/` (Next.js-style file routes) | `routes/` | typed go_router routes, one thin file per screen; part of the app layer |
| `components/` | `widgets/` | Flutter vocabulary |
| `hooks/` | `hooks/` | `flutter_hooks` custom hooks |
| `stores/` (zustand) | `providers/` | Riverpod Notifiers are the stores; no extra layer |
| `features/*/api/` (fetchers + React Query hooks) | `features/*/api/` | Riverpod repositories over the local DB / Serverpod; they cache, dedupe and expose `AsyncValue` like React Query |
| `lib/` (preconfigured libraries) | `core/` | `lib/lib/` is confusing; holds configured Serverpod client, Sentry, logger, haptics |
| `types/` | `models/` | Dart classes, not type-only files |
| page components | `features/*/screens/` | real screens stay in the feature; `routes/` files are thin wrappers |
| `index.ts` | `<feature>.dart` barrel | public API of the feature |

```
domownik_server/             Serverpod server (endpoints, *.spy.yaml models, migrations); lib/src/<feature>/ + lib/src/core/
domownik_client/             Generated client + generated SQLite migrations (do not edit)
domownik_flutter/lib/        (Dart package name: `domownik`)
  main.dart                  only calls bootstrap()
  driver.dart                dev entry used by `serverpod start` (Flutter driver extension for agents)
  app/                       APPLICATION LAYER: composes features, nothing else imports it
    app.dart                 root widget (theme, MaterialApp.router, locale)
    bootstrap.dart           init order: env → Sentry → serverpod client → sync session → router
    background_work.dart     what runs next to the screens (reminders, notices, uploads, Google Calendar)
  routes/                    APPLICATION LAYER, typed go_router routes (see Navigation). Thin wrappers only.
  features/                  FEATURE MODULES (see below)
  widgets/                   shared widgets (buttons, tiles, skeletons, error/offline views)
  hooks/                     shared custom hooks (use_form_group.dart, use_debounced.dart, …)
  providers/                 global Riverpod state: auth_provider.dart, sync_session_provider.dart,
                             sync_status_provider.dart, settings_provider.dart
  core/                      configured infrastructure: serverpod_client.dart, sentry.dart,
                             logger.dart, haptics.dart. Features use these, never raw package setup.
  config/                    env.dart (envied), *Config classes
  theme/                     app_theme.dart, colors.dart, typography.dart
  i18n/                      slang translation files + generated strings.g.dart
  models/                    shared UI models / typedefs / extension types
  utils/                     small pure helpers, one concern per file
domownik_flutter/test/       mirrors lib/; test/testing/ holds fakes, fixtures, pump helpers
packages/widgetbook/         Widgetbook catalogue for widgets/
bricks/                      mason bricks (feature)
scripts/                     check_imports.sh, check_metrics.sh, generate_passwords.sh, generate_icons.sh, mcp.sh
docs/design/                 design system, tokens, mockups (see Design)
```

### A feature

```
features/notes/
  notes.dart                 PUBLIC API (barrel): the only file others may import
  api/                       data access: @riverpod repositories over the local sync session and
                             Serverpod endpoints (notes_repository.dart, note_by_id_provider.dart)
  providers/                 feature UI state shared by several widgets of this feature
                             (notes_filter_provider.dart) + derived providers (filtered_notes_provider.dart)
  screens/                   notes_list_screen.dart, note_detail_screen.dart
  widgets/                   widgets used only by this feature
  hooks/                     hooks used only by this feature (use_note_form.dart)
  models/                    UI-only freezed types (synced models come from Serverpod)
  utils/                     feature-local helpers / extensions
```

`api/` vs `providers/`: `api/` = data that lives in the DB or on the server (async, `AsyncValue`). `providers/` = in-memory UI state shared across widgets (sync Notifiers + derived values). Only create the folders you need. A tiny feature can be `api/` + `screens/`.

### Import rules

- Inside a feature: relative imports.
- Into a feature from `app/` or `routes/`: only through its barrel, `import "../features/notes/notes.dart";`. The barrel exports explicitly: `export "screens/notes_list_screen.dart" show NotesListScreen;`.
- Features must not import other features. If two features need the same thing:
  - shared widget → `widgets/`, shared state → `providers/`, shared logic → `utils/` or `core/`;
  - screen-level composition (feature A shows a widget from feature B) → do it in the route file by passing widgets/callbacks in, e.g. `NoteDetailScreen(attachmentsSlot: AttachmentsList(...))`.
- `widgets/`, `hooks/`, `providers/`, `core/`, `utils/`, `models/` must not import from `features/`, `routes/` or `app/`. Features must not import `routes/` (no route classes, no `GoRouter`, no `context.go`).

CI (`ci.yaml`: on pull requests, and on `main` as the first job of `cd.yaml`) runs `scripts/check_imports.sh`, which fails on `features/<a>/…` importing `features/<b>/…`, `app/`/`routes/` reaching past a feature barrel, shared code importing `features/`, or anything outside `app/`/`routes/` importing `routes/`. Don't weaken it.

## Stack (approved packages)

Use these; ask before adding anything else.

| Need | Package | Notes |
| --- | --- | --- |
| Backend, typed RPC, ORM | `serverpod` 4 | endpoints are the "server actions": call `client.<endpoint>.<method>()`, fully typed |
| Offline sync | `serverpod_offline_sync` | experimental, see Sync |
| Auth | `serverpod_auth_idp` | see Auth |
| Global/async state | `riverpod` 3 + `riverpod_generator` + `riverpod_lint` | providers ≈ Jotai atoms, derived providers ≈ derived atoms |
| Local state | `flutter_hooks` + `hooks_riverpod` | |
| Navigation | `go_router` + `go_router_builder` | typed routes, URL tree in `routes/app_routes.dart` |
| i18n | `slang` + `slang_flutter` | typed, namespaced per feature |
| Immutable models | `freezed`, `fast_immutable_collections` | |
| Env | `envied` (+ `envied_generator`) | typed, obfuscated env |
| Assets | `flutter_gen_runner` | typed assets: `Assets.images.logo.image()`, never string paths |
| Forms | `reactive_forms` + `reactive_forms_generator` | react-hook-form equivalent: typed form generated from a model (`@Rf`, `@RfControl`) |
| Component catalogue | `widgetbook` + `widgetbook_generator` | Storybook equivalent |
| Errors / logs | `sentry_flutter`, `talker_flutter` + `talker_riverpod_logger` | via `core/`; in-app log viewer, provider observer |
| Time | `clock` | `clock.now()` everywhere, never `DateTime.now()` |
| Loading states | `skeletonizer` | skeletons generated from the real widgets |
| Motion | `motor` (springs, state-driven), `flutter_animate` (enter/exit effects) | |
| Material plumbing | `material_ui` | replaces `package:flutter/material.dart` (deprecated in Flutter 3.50): `MaterialApp.router`, `ThemeData`, localizations. Never import `flutter/material.dart` |
| Spacing | `gap` | `Gap(AppSpacing.md)` instead of `SizedBox` spacers |
| Icons | `phosphor_flutter` | approved 2026-12-02. Fonts only: its Dart classes extend `IconData`, which is `final` since Flutter 3.50, so icons are declared in `theme/app_icons.dart` (`AppIcons.house`). Never import `package:phosphor_flutter` |
| App version | `package_info_plus` | approved 2026-12-11; only in `providers/app_version_provider.dart` |
| App directories | `path_provider`, `path` | only in `utils/resolve_database_path.dart`, `core/local_bytes_io.dart` and `core/old_ai_model_io.dart` |
| HTTP (third-party APIs) | `dio` | approved 2026-12-06; Google Calendar REST in `core/google_calendar_api.dart`. Serverpod calls stay on the generated client |
| Google account (Calendar scope) | `google_sign_in` | approved 2026-12-06; only through `core/google_account.dart` |
| Icon shortcuts, home widgets, share into the app | `quick_actions`, `home_widget`, `receive_sharing_intent` | approved 2026-12-06; wired only in `app/incoming.dart` and `core/home_widgets.dart`. On macOS `core/mac_widget_bridge.dart` stands in for `home_widget`. Native setup: `docs/native-setup.md` |
| In-app updates (Android) | `in_app_update` | approved 2026-12-11; Google Play flexible updates, only through `core/app_update.dart` (started in `app/bootstrap.dart`). iOS and macOS testers get updates from TestFlight |
| In-app updates (Windows) | `auto_updater`, `auto_updater_winsparkle` | approved 2026-12-24; WinSparkle over the GitHub releases, only through `core/windows_update.dart` (started by `core/app_update.dart`). Signed with the `WINDOWS_UPDATE_KEY` secret, see `docs/release.md` |
| Medicine barcodes | `mobile_scanner` (app), `xml` (server) | approved 2026-12-11; the camera only through `core/barcode_scanner.dart` (`BarcodeCamera`). The server keeps the register of medicinal products (RPL, `medicine/medicine_registry.dart`) in memory and answers `medicineRegistry.lookup(gtin)` |
| Diabetyk24 order import | `flutter_inappwebview`, `flutter_secure_storage`, `html` | approved 2026-12-16; personal use, allowed by the shop. Sign-in in a WebView (`core/diabetyk24_sign_in_view.dart`, the shop's reCAPTCHA needs a real browser), session cookies only in secure storage (`core/diabetyk24_session_store.dart`), account pages over `dio` (`core/diabetyk24_api.dart`) parsed in `features/medicine/utils/diabetyk24_orders.dart`. Phones only: the shop refuses cloud servers, and on web CORS blocks it. At most one automatic check a day. The first check reads a year of orders page by page, later ones only the new ones; every check adds the diabetes supplies the cabinet lacks with stock 0 (`features/medicine/utils/diabetyk24_history.dart`), one the person removed does not come back |
| ToMojDom password | `flutter_secure_storage` | approved 2027-01-01; only through `core/tomojdom_login_store.dart`, on the device it was typed on, never on our server. That device signs in again when the portal ends the session (`features/apartment/api/tomojdom_connection.dart`) |
| Web links | `url_launcher` | approved 2026-12-24; only through `core/link_opener.dart`, in widgets `openLink(context, link)` (`widgets/open_link.dart`): http(s) pages only, in the browser, and the link lands on the clipboard when nothing can open it |
| Server mail (IMAP), hashing | `enough_mail`, `crypto` (server; `crypto` also in the app, for the sign-in in the browser) | household e-mail poller in `domownik_server/lib/src/inbox/` |
| AI (server) | none: Gemini REST over `dart:io` | approved 2026-12-21, replaces the on-device model and OCR; everything in `domownik_server/lib/src/ai/` (`AiModel`, `Gemini`), on only with `geminiApiKey`, the cheapest Flash-Lite model the key can reach. Reads photos and answers the packing assistant (`AssistantEndpoint`) and checks household e-mails: there the rules propose first, the answer is validated field by field (`inbox/mail_ai_review.dart`) and a failure keeps the rules' proposal. See AI assistant |
| Tests | `flutter_test`, `spot`, `mocktail`, `patrol` (E2E, none yet) | |
| Scaffolding (dev tool) | `mason` | bricks in `bricks/`, e.g. `mason make feature` |
| Agent tooling | Serverpod MCP (`serverpod mcp-server`) + Dart & Flutter MCP (`dart mcp-server`) | migrations, hot reload, logs, analyzer, tests |

Rules for generated code: everything runs through one build_runner (`melos build_runner`), except `serverpod generate` (or `serverpod start`) and `dart run slang`.

### How to use them

**Forms (reactive_forms_generator).** A form = a freezed model in the feature's `models/` annotated with `@Rf()`; each field gets `@RfControl(validators: [...])`. Add `part "x.gform.dart";` and run build_runner. Use the generated `<Model>FormBuilder`, typed controls (`formModel.titleControl`) and `formModel.model` for the result. No `Map<String, Object?>` and no string control names. Validators must be const constructors, top-level functions or static fields. The form itself is local state: create it in the screen with the `useFormGroup` hook, never in a provider and never as a field of a widget class.

```dart
@freezed
@Rf()
abstract class NoteForm with _$NoteForm {
  const factory NoteForm({
    @RfControl(validators: [RequiredValidator()]) @Default("") String title,
    @RfControl() @Default("") String body,
  }) = _NoteForm;
}
```

`useFormGroup` is our `useForm`: it creates the form once per widget lifetime and disposes it with the widget. It lives in `hooks/use_form_group.dart`:

```dart
T useFormGroup<T extends FormGroup>(T Function() create, [List<Object?> keys = const []]) {
  final form = useMemoized(create, keys);
  useEffect(() => form.dispose, [form]);
  return form;
}
```

Usage in a screen (pass `keys` when the form must be recreated, e.g. a different note id):

```dart
class NoteEditScreen extends HookConsumerWidget {
  const NoteEditScreen({required this.note, required this.onSaved, super.key});
  final Note note;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = useFormGroup(() => NoteFormForm.formElements(NoteForm(title: note.title)), [note.id]);
    // build fields with the generated builder / typed controls, submit via form.model
    ...
  }
}
```

- Don't pull in other form packages (`flutter_hook_form`, `zard_flutter`, `flutter_form_builder`).
- Reusable form logic (submit + "is submitting" + server errors) goes into a feature hook, e.g. `use_note_form.dart`, built on `useFormGroup`.
- Server-side errors (e.g. "email taken") are set on the control with `control.setErrors({...})`, messages come from slang.

Check the exact generated names (`<Model>Form`, `formElements`, builder widget) in the `.gform.dart` output; adapt the call above to them.

**Assets (flutter_gen).** Add files under `assets/`, list them in `pubspec.yaml`, run build_runner, use `Assets.<folder>.<name>`. Generated into `lib/gen/` (never edit).

**Env (envied).** `envied` is the only way the app gets configuration.

- Every variable is declared in `config/env.dart` (`@Envied(path: ".env")`) and used as `Env.<name>`. Mark anything sensitive `@EnviedField(obfuscate: true)`.
- Add every new key to `example.env` (with a dummy value) in the same PR. Never commit `.env`.
- Per-environment values (dev / staging / prod, CI): select a different file with `@Envied(path: ...)` per flavor, or let CI write `.env` before build_runner. Values flow through envied in every case.
- No `--dart-define`, `String.fromEnvironment`, `Platform.environment` or hardcoded URLs/keys.
- Obfuscation is not security: anything in the app can be extracted. Real secrets (client secrets, privileged API keys) stay on the server in `config/passwords.yaml`.

**Logging (talker).** `core/logger.dart` exposes one `Talker` instance (`appLogger`). Use `appLogger.info/warning/error/handle(e, st)`, never `print` or `debugPrint`. `TalkerRiverpodObserver` is registered on the root `ProviderContainer` (debug/profile only for provider state logs). The history is shown by our own log viewer (`features/settings/screens/logs_screen.dart`, route `/settings/logs`), opened by tapping the version in Settings `AboutConfig.tapsToLogs` (15) times, in release builds too: logs must stay free of personal data. Talker's `TalkerScreen` is not used (it is built on `flutter/material.dart`). Errors also go to Sentry through `core/sentry.dart` (`reportError`).

**Time (clock).** Production code calls `clock.now()` (package `clock`), never `DateTime.now()`. Tests freeze time with `withClock(Clock.fixed(DateTime(2026, 10, 17, 12)), () { ... })`.

**Skeletons (skeletonizer).** A loading state renders the real widget tree with fake data inside `Skeletonizer(enabled: true, child: ...)`. Fake data lives next to the screen as a const fixture (`notes_list_fixtures.dart`). Don't hand-draw grey boxes; use `Skeleton.ignore` / `Skeleton.replace` for parts that shouldn't be shimmered.

**Motion.** State-driven motion (sizes, offsets, toggles, drag/fling) uses `motor` (`SingleMotionBuilder` / `MotionBuilder` with `CupertinoMotion.smooth()` / `.snappy()` / `.bouncy()` or `MaterialSpringMotion`). One-off entrance/exit effects use `flutter_animate` (`.animate().fadeIn().slideY()`). Durations, curves and motion presets live in `config/motion_config.dart`. Respect `MediaQuery.disableAnimations` (reduce motion). No raw `AnimationController` unless both packages can't do it.

**Spacing (gap).** `Gap(...)` / `SliverGap(...)` between children of flex/scroll widgets, with values from the spacing scale in `config/` (no magic numbers). `Padding` stays for padding.

**Scaffolding (mason).** New features start from `mason make feature --name notes` (run from the repo root after `mason get`), which creates the barrel, `api/`, a screen, a route file in `routes/<name>/` (you add it to the tree in `app_routes.dart`), pl/en translation files and the test folder. Bricks live in `bricks/` and are updated in the same PR whenever these conventions change.

**Agent tooling (MCP).** Two MCP servers are configured in the repo (`.mcp.json` for Claude Code, `.cursor/mcp.json` for Cursor; generated by `serverpod create`, committed):

```json
{
  "mcpServers": {
    "serverpod": { "command": "bash", "args": ["scripts/mcp.sh", "serverpod", "mcp-server", "--server-dir", "domownik_server"] },
    "dart": { "command": "bash", "args": ["scripts/mcp.sh", "dart", "mcp-server"] }
  }
}
```

- `scripts/mcp.sh` starts each server with the FVM-pinned SDK first on `PATH`. Clients otherwise use the global `dart`, and the `serverpod` CLI (activated with the pinned Dart) fails with "Can't load Kernel binary". Keep both files identical.
- Claude Code: `.claude/settings.json` (committed; the rest of `.claude/` is ignored) pre-approves both servers via `enabledMcpjsonServers`. Check with `/mcp`.
- The `serverpod` CLI must match the `serverpod` version in the pubspecs: `.fvm/flutter_sdk/bin/dart pub global activate serverpod_cli <version>` (re-run after changing the pinned Flutter).

- `serverpod` drives the running `serverpod start` session. A session must be running (`serverpod start`, or `serverpod runner start` in the background). Tools: `create_migration`, `apply_migrations`, `create_repair_migration`, `hot_reload`, `hot_restart`, `spawn_flutter_app`, `tail_server_logs`, `tail_flutter_logs`, `tail_runner_logs` (works without a session: use it to see why the server is down), `get_flutter_app_dtd`.
- `dart` (official Dart & Flutter MCP) gives analyzer diagnostics, symbol resolution, test runs and runtime inspection of the Flutter app.
- Agents use these instead of guessing: after model changes → `create_migration` then `apply_migrations`; after code changes → `hot_reload`; on errors → `tail_server_logs` / `tail_flutter_logs` before editing.
- Never run `create_repair_migration` or `--force` variants without asking.
- `.mcp.json` (+ its `.cursor/mcp.json` copy) is the only MCP setup. Don't install the Flutter agent plugin (it duplicates the `dart` server and brings rules that conflict with this file).

The runner: `serverpod start` (in `domownik_server`) runs codegen, the server and the Flutter app (`lib/driver.dart`) with hot reload. If nothing is running, start it with `serverpod runner start`, which returns once the server is up and leaves it running; `serverpod runner status` prints its state and addresses. If it fails, fix the cause it reports (build error, port in use) instead of retrying. Leave it running; `serverpod runner stop` only when asked. To let the Flutter driver type, set `enableTextEntryEmulation: true` in `lib/driver.dart` and `hot_restart`.

**AI assistant.** No model runs on the phone. The app talks to the server through the `Assistant` interface in `core/assistant.dart` (`ServerAssistant` calls `client.assistant`); watch `assistantProvider` (null when it is switched off in Settings or there is no household) and never make the UI wait on it: offline, without the server's key or over the daily limit the form works as if there was no photo.

- Photo forms: the photo is attached and the form usable at once; `usePhotoReading` asks in the background and fills only the fields the person hasn't changed since the photo. `PhotoReadingCard` shows what was filled in or why nothing was, with a retry.
- Agents that change data (the packing rules assistant) only propose: the person ticks the changes to apply, and the save gets an undo snackbar.
- Server: prompts in English, answers constrained by a JSON schema (`ai/ai_values.dart`); check every value the model returns before using it. Every endpoint method checks the sign-in, the household membership, the photo's size and type and the daily limit. Never log photos, prompts or answers.
- Tests use `FakeAssistant` (app) or `FakeAiModel` (server), never the model.

**Widgetbook.** Every widget in `widgets/` gets a use case in `packages/widgetbook` with `@widgetbook.UseCase(name: ..., type: ...)`; knobs for each public parameter. Run with `melos widgetbook`.

**Tests.** `spot` for widget-test selectors and assertions (`spot<NoteTile>().withChild(spotText(...)).existsOnce()`, `act.tap(...)`), with its timeline report on failure. `mocktail` for fakes of classes you don't own (no codegen mocks). There are no E2E tests yet; when they come, they use `patrol` in `domownik_flutter/integration_test/` and cover sign-in, offline create → reconnect → synced, and deep link cold start.

## Dart style

- Imports: double quotes; relative inside `lib/`; `package:` in `test/`. Let `dart fix` sort them.
- Strings: double quotes everywhere. Line length: 120. Trailing commas on multi-line lists.
- Prefer records, pattern matching (switch expressions), `final`, `const` constructors.
- Constructors use the class name (`const Foo()`), not the `new()` primary-constructor form; see Toolchain notes.
- File names describe the role: `*_screen.dart`, `*_repository.dart`, `*_provider.dart`, `use_*.dart`, `*_config.dart`, `*_fixtures.dart`. One public widget/class per file.
- Extensions are named `<Purpose>X` (`extension BuildContextX on BuildContext`).
- Config classes: `abstract class <Area>Config` with only `static const` members.
- Collections: `IList` / `IMap` / `ISet` in state and models (`.toIList()`, `.lock`, `const IList.empty()`, `@Default(IListConst([]))`).
- Private sub-widgets in the same file are prefixed with `_`.
- Follow `taxonomy.md`: one name per domain entity across models, providers, folders and routes.

## Models

Synced/persisted data: Serverpod models (`*.spy.yaml`), used directly. Don't mirror them with freezed.

```yaml
class: Note
table: note
database: sync        # device SQLite + server Postgres, synced via CRDT
fields:
  title: String
  body: String
  updatedAt: DateTime
```

Local-only persisted data (drafts, prefs): `database: client`. Server-only: `database: server`. UI / view models: freezed in the feature's `models/`.

### Offline-sync modelling constraints (enforced by serverpod_offline_sync)

- Every synced table: `database: sync`, UUID primary key (`UuidValue`, v7). Generate IDs on the client.
- `spaceId` is maintained by the sync layer. Only set it to target a shared space on purpose.
- 1:1 relations must have a nullable FK. Non-nullable FKs must be `deferred`.
- The only allowed non-synced → synced relation is `spaceId → offline_sync_spaces.id`. No check constraints.
- Unique indexes must include `spaceId`.
- The synced table list must match on server and client. Always regenerate both sides together.
- SQLite ≠ Postgres: store `DateTime` in UTC, be careful with decimals and JSON columns.

`Household` (`domownik_server/lib/src/household/`) is the first synced table; `client.createSyncSession` is only generated once at least one `database: sync` model exists.

## State: hooks vs Riverpod

| State | Where | Examples |
| --- | --- | --- |
| Ephemeral, owned by one widget | hook | text controllers, form fields, expanded/collapsed, tab index, animation, scroll, "is submitting" |
| Shared between widgets of a feature | Riverpod in feature `providers/` | filters used by list + app bar, selection, current user |
| Data from DB / server | Riverpod repository in `api/` | notes list, note by id |
| Global app state | `providers/` (root) | auth session, sync status, settings, locale |

### Hooks

- Pick the smallest base class: `StatelessWidget` by default, `HookWidget` for local state, `ConsumerWidget` to watch providers, `HookConsumerWidget` only when a widget needs both. Don't write `StatefulWidget` unless a hook genuinely can't do it. The feature brick starts screens as `StatelessWidget`.
- Use built-ins: `useState`, `useTextEditingController`, `useFocusNode`, `useAnimationController`, `useMemoized`, `useEffect`, `useTabController`, `useScrollController`.
- Extract reusable logic into custom hooks named `use<Name>` (feature `hooks/` or shared `hooks/`). A custom hook returns a record or a small class, never a widget:

```dart
({TextEditingController query, String debounced}) useSearchQuery({String initial = ""}) {
  final query = useTextEditingController(text: initial);
  final text = useValueListenable(query).text;
  final debounced = useDebounced(text, SearchConfig.debounce);   // shared hook in hooks/
  return (query: query, debounced: debounced);
}
```

- Forms are never built from loose `TextEditingController`s: use `useFormGroup` (see Forms).
- Hook rules: call hooks unconditionally, at the top of `build`, same order every time.

### Riverpod (3.x, code generation only)

- `@riverpod` / `@Riverpod(keepAlive: true, dependencies: [...])` with `part "x.g.dart";`. No hand-written `Provider(...)` declarations.
- Repositories (`api/`) expose data; Notifiers in `providers/` hold shared UI state; derived values are plain `@riverpod` functions that `ref.watch` both.
- `ref.watch` in `build`, `ref.read` in callbacks; wrap fire-and-forget futures in `unawaited(...)`.
- Check `ref.mounted` after `await` in notifiers before touching state.
- `riverpod_annotation` doesn't export `.select`; import `hooks_riverpod` next to it when you need it. `Override` lives in `package:hooks_riverpod/misc.dart`.
- Render `AsyncValue` with a switch:

```dart
return switch (ref.watch(notesRepositoryProvider)) {
  AsyncError(:final error, :final stackTrace) => ErrorView(error, stackTrace: stackTrace),
  AsyncData(:final value) => _NotesList(value),
  _ => const NotesListSkeleton(),
};
```

Every loading state is a `Skeletonizer` over the real widgets (see Skeletons), not a bare spinner.

## Data layer (`api/`)

- One repository per resource, a `@riverpod` class reading from the local sync session, exposing `Stream`/`Future` of immutable data.
- Writes go to the local session; the sync engine pushes them. No manual outbox or retry.
- Server-only operations (must be online) call `client.<endpoint>` and surface a clear offline error. Optimistic update → call → on failure `ref.invalidateSelf()` and return false.

```dart
part "notes_repository.g.dart";

@riverpod
class NotesRepository extends _$NotesRepository {
  @override
  Stream<IList<Note>> build() async* {
    final session = await ref.watch(syncSessionProvider.future);
    yield* Note.db
        .watch(session, orderBy: (t) => t.updatedAt, orderDescending: true)
        .map((rows) => rows.toIList());
  }

  Future<void> upsert(Note note) async {
    final session = await ref.read(syncSessionProvider.future);
    await Note.db.upsertRow(session, note.copyWith(updatedAt: clock.now().toUtc()));
  }
}
```

- **Update rows with `storeChanges`, not `updateRow`** (`utils/store_changes.dart`; the server has its own copy in `lib/src/core/`). Sync merges field by field and a plain `updateRow` stamps every column as new, so it undoes what the other person changed meanwhile. Pass `since:` the row the edit started from, and `together:` for columns that only make sense as a set (an amount and its shares).
- **Single steps and undo use `changeStored`** (same file): it reads the row as it is now and changes only what the step is about. Never pass a row that may be out of date (from before an undo snackbar, from the list on screen) as `since:`: fields that look the same in both are not written, so the step does nothing.
- Clear a field of a Serverpod model with `row.copyWith(...)..field = null`. `dart fix` removes a literal `field: null` from `copyWith`, and the old value stays.
- **What two people may change at once is a row each, not a number both overwrite.** The stock of a medicine is the counted `stock` (at `stockCountedAt`) plus later `Purchase`s minus later `MedicineUsage`s: read it through `medicinesProvider` or `withCurrentStock` (`utils/medicine_stock.dart`), never the raw column. The household's ratio is the newest `HouseholdRatio` not later than the month: `HouseholdState.ratioIn(month)`.
- Write into the household with `writeInHousehold`; its space for server calls comes from `householdSpace(ref)`, the row from `currentHousehold(session)`.

Verify the exact local-DB query/watch API against current Serverpod docs. The client database and offline sync are still evolving (offline sync is experimental).

### On the server

- A member must be able to go: a new server-only table or outside connection that belongs to a person or a household is also cleared in `household/household_exit.dart` (leaving, being taken out, deleting the account).
- `domownik_server/lib/src/core/` holds what endpoints share: `requireMember` (first line of every method that takes a space), `householdWriter`, `storeChanges`, `SpaceLocks` (tokens of outside services: one call per household at a time), `sendHttp`, `Poller`, `RecentCache`.
- Reads of a synced table cover every household the acting user is in. Filter with `t.spaceEquals(space)`, also in deletes and counts.
- Addresses people paste are fetched only through `WebFetch` (it keeps them out of the server's network).

## Sync & session lifecycle

- `providers/sync_session_provider.dart` owns the session (`keepAlive`, `Future<OfflineSyncDatabaseSession>`). It opens once a user is signed in (`persistentUserId` = `authUserId`) and throws `SignedOutException` otherwise; `app/bootstrap.dart` awaits it at startup when a session is stored.
- Opened with `client.createSyncSession(dbPath, isDebugMode: kDebugMode, persistentUserId: …)`; path from `resolveDatabasePath(SyncConfig.databaseFileName)`, a bare name on web.
- `client.offlineSync.syncContinuously(session)` starts only after authentication (otherwise `Unauthorized`) and is restarted after `SyncConfig.retryDelay` when the stream ends. `syncOnce` for pull-to-refresh.
- On logout/dispose: `await syncSubscription.cancel();` then `await session.close();` (done in the provider's `onDispose`).
- Sync status (synced / pending / offline) comes from `providers/sync_status_provider.dart`; never block UI on it.
- Web: `web/` ships `sqlite3.wasm` + `db_worker.js` matching `sqlite3` / `sqlite_async` in `pubspec.lock` (currently sqlite3 3.9.2, sqlite_async 0.14.5); update them together. The app compiles its own worker: from the repo root `dart compile js -O4 -Dsqlite3.dartbigints=false --no-source-maps --packages=.dart_tool/package_config.json -o domownik_flutter/web/db_worker.js <pub cache>/sqlite_async-<version>/lib/src/web/worker/worker.dart` (delete the `.deps` file). A worker older than the wasm file can't open the database at all (`LinkError` in the console). Test multiple tabs + refresh when touching storage.

## Auth

- `serverpod_auth_idp` (server) / `serverpod_auth_idp_flutter` (app), JWT token manager. Google is the only enabled IdP (the template's email IdP was removed); the app asks for the server address on the sign-in screen (`serverUrlProvider` in `core/serverpod_client.dart`, `SERVER_URL` in `.env` is only the default).
- Providers: Email, Google, Apple; Anonymous where sync should work before sign-up. The spec signs in with Google. Each provider is disabled by default: enable it in `server.dart` and add its endpoint class (`class GoogleIdpEndpoint extends GoogleIdpBaseEndpoint {}`).
- Secrets: `config/passwords.yaml` (server; create locally with `scripts/generate_passwords.sh`), envied (app, public client IDs only). Never commit or log them.
- After adding a provider: generate + create & apply migration (`M` in `serverpod start`).
- Computers (macOS, Windows, Linux) sign in through the person's browser: `core/browser_sign_in.dart` listens on `BrowserSignInConfig.redirectUri` and the server exchanges the code (`googleIdp.loginWithCode`). That address is registered on the web client in Google Cloud, so changing it there comes first. Google Calendar syncs from phones only (`GoogleAccount.available`).

## UI

- Screens live in the feature's `screens/` and are named `<Thing>Screen`.
- Styling via `context.appColors`, `context.typo` and theme extensions (see Design). No `Color(0x…)` outside `theme/` (lint `avoid_hardcoded_color`).
- Photos open in the app (`openAttachment` / `showPhotoViewer`), not in the share sheet; `RecordAttachments(showPhotos: true)` shows them in the content. Calls with a file, or that wait for an outside service, go over `patientClientProvider`: the ordinary client gives a whole call 20 seconds.
- Haptics: only via the wrapper in `core/haptics.dart` (`AppHaptics.wrapperLight(...)`), registered as `haptic_wrappers` in the root `analysis_options.yaml`. A shared widget that triggers haptics itself goes into `haptic_owning_widgets` there; its callers then pass business-only callbacks.
- Accessibility: icon buttons have tooltip + semanticLabel; respect text scaling; never convey state by color alone.
- Saving a form goes through `useSave` (one save per double tap, a snackbar when it fails), actions on the server through `useAsyncAction`.
- Every screen works from 320 px to a desktop window. `context.windowSize` decides about navigation and sheets only; inside a screen use `AppScreen`: `side:` (+ `sideFirst:`) for a second column, `wide: true` with `SliverCards` / `MasonryColumns` for grids of cards, `ReadingWidth` for a control above such a grid. Without them the content stays one column of 600. No `MediaQuery` width checks in features. Add a new main screen to `test/routes/window_sizes_test.dart`.
- Mouse and keyboard come with `Pressable`; don't add tap targets without it.
- Reuse `widgets/` before writing new ones: `DateChipField`, `MemberPicker`, `SectionLabel`, `CardHeader`, `SliverErrorView`, `AppCard(onTap:)` for a tappable card, `Pressable` instead of a bare `GestureDetector`. Amounts that must not break use `AmountText`; a card that would claim "nothing here" before its data is read goes in `UntilRead`.
- Keep `build` short: a big screen is composed of section widgets with their own providers and hooks, and what a sheet saves is worked out by a pure, tested function in the feature's `utils/`. New shared widgets get a Widgetbook story.
- A screen that shows something relative to today watches the day with `useToday()` (`hooks/use_today.dart`): the app stays in memory overnight, and the hallway board never leaves the screen.
- Offline is a normal state, not an error: show local data with a subtle offline/syncing indicator.

## Design

Wygląd apki opisuje `docs/design/` (motyw Ceramika). Przed pracą nad UI przeczytaj `docs/design/README.md` i `docs/design/design-system.md`. Plan wdrożenia: `docs/design/HANDOFF.md` (jeden krok = jeden PR).

- Wartości tylko z `docs/design/tokens.json`, przez `theme/` i `config/`. Makiety w `docs/design/screens/` (i zrzuty w `docs/design/png/`) to referencja układu, nie kod.
- Jeden wygląd na iOS i Android: własne widgety z `widgets/`, bez Material/Cupertino look (bez ripple, bez `Icons.*`).
- Ikony: `phosphor_flutter` (zatwierdzony 2026-12-02), tylko przez `AppIcons` z `theme/app_icons.dart` (brakującą ikonę dopisz tam z kodem znaku z pakietu).
- Logo („Dom z oczkiem”): źródła SVG w `docs/design/brand/` (warianty `lg`/`md`/`sm`/`xs` według rozmiaru, znak jasny/ciemny/mono). Ikony aplikacji na wszystkie platformy generuje `scripts/generate_icons.sh` (rsvg-convert + ImageMagick); po zmianie logo uruchom go i zacommituj PNG. Nie edytuj ikon ręcznie.
- Fonty Gabarito i Onest (OFL) leżą w `domownik_flutter/assets/fonts/`; rejestracja w `pubspec.yaml` to krok 1 HANDOFF.

## Navigation (go_router, typed routes)

Packages: `go_router`; dev: `go_router_builder` (runs in build_runner). `routes/router.dart` creates the one `GoRouter` (`createRouter()`), `app/bootstrap.dart` passes it to `App`. `build.yaml` sets `duplicate_route_paths: error`.

### File conventions

```
lib/routes/
  app_routes.dart              THE URL TREE: top-level @TypedGoRoute / @TypedStatefulShellRoute classes
                               with their `routes:`; part "app_routes.g.dart" generates $appRoutes + mixins
  router.dart                  createRouter(): GoRouter(routes: $appRoutes, redirect, errorBuilder, …)
  not_found.dart               errorBuilder for unknown URLs (replaces go_router's Material default)
  _guards.dart                 requireSignedIn(), added together with the sign-in route
  notes/notes_route.dart       → /notes            class NotesRoute extends GoRouteData with $NotesRoute
  notes/note_route.dart        → /notes/:id
  notes/note_edit_route.dart   → /notes/:id/edit
```

- The tree lives only in `app_routes.dart`. go_router_builder only reads annotations on top-level route classes, so top-level routes (the tab shell, sign-in, onboarding) are declared there; every child route class lives in its own file under `routes/<feature>/` and is listed in its parent's `routes:`.
- Child route files import `../app_routes.dart` for their generated `$<Name>Route` mixin (a circular import, which Dart allows).
- Path params are constructor fields (`notes/:id` ↔ `final String id`); other fields become query params (`String? tag` ↔ `?tag=`). Non-string types (`int`, `DateTime`, enums) are parsed by the generated code.
- Tabs: `TypedStatefulShellRoute` + `StatefulShellRouteData` (`StatefulShellRoute.indexedStack`, state preserved per tab), branches via `TypedStatefulShellBranch`. The shell's `builder` renders the tab bar from `widgets/`.

```dart
// lib/routes/app_routes.dart
@TypedGoRoute<NotesRoute>(
  path: "/notes",
  routes: [
    TypedGoRoute<NoteRoute>(path: ":id", routes: [TypedGoRoute<NoteEditRoute>(path: "edit")]),
  ],
)
class NotesRoute extends GoRouteData with $NotesRoute { … }   // or the shell route once tabs exist
```

### Route files are thin

A route file only: declares its params, renders a feature screen imported through the feature barrel, and wires navigation callbacks. No business logic, no providers, no styling.

```dart
// lib/routes/notes/note_route.dart
import "package:flutter/widgets.dart";
import "package:go_router/go_router.dart";

import "../../features/notes/notes.dart";
import "../app_routes.dart";
import "note_edit_route.dart";

class NoteRoute extends GoRouteData with $NoteRoute {
  const NoteRoute({required this.id});

  final String id;

  @override
  Widget build(BuildContext context, GoRouterState state) => NoteDetailScreen(
    id: id,
    onEdit: () => NoteEditRoute(id: id).push<void>(context),
    onClose: () => context.pop(),
  );
}
```

```dart
// lib/routes/notes/notes_route.dart
class NotesRoute extends GoRouteData with $NotesRoute {
  const NotesRoute({this.tag});

  final String? tag; // query param ?tag=

  @override
  Widget build(BuildContext context, GoRouterState state) => NotesListScreen(
    tag: tag,
    onOpenNote: (id) => NoteRoute(id: id).push<void>(context),
  );
}
```

### Rules

- Features never navigate by themselves. Screens expose callbacks (`onOpenNote`, `onDone`, …); the route file maps them to typed route calls. Features never import `go_router`, so swapping the router only touches `lib/routes/` and `app/`.
- Use only generated, typed navigation: `XRoute(...).go(context)` / `.push<T>(context)` / `.replace(context)`, `await XRoute().push<T>(context)` for results, `.location` when a URL string is needed. No hand-built URI strings, no `context.go("/…")`.
- Back returns to where the person came from. Opening a screen is `.push<void>(context)`, also across tabs (it lands on the current tab's stack); `.go(context)` replaces the history, so keep it for switching to a tab's root or to a module in the side bar (wide windows), sign-in / onboarding, board mode and the fallback when there is nothing to pop. Back on a tab's root goes to Today, and only from Today out of the app (`TabShell.onBackToFirst`). Covered by `test/routes/back_navigation_test.dart`.
- Auth gating: one top-level `redirect` in `createRouter()` calling `requireSignedIn(state)` from `routes/_guards.dart` (returns the sign-in `location` or null; added together with the sign-in route), with `refreshListenable` driven by `authProvider` so sign-in/out re-runs it. The helper reads auth state from `appContainer` created in `app/bootstrap.dart`. An anonymous account counts as signed in. A per-route rule overrides `redirect(context, state)` on the route class.
- Unsaved-changes protection: override `onExit(context, state)` on the route class; the screen reports dirtiness through a callback or a feature provider.
- Deep links / cold start: every route must render from its URL alone (path + query params). Load data by id from the local DB, never pass objects in memory (`$extra` is not allowed: it doesn't survive a cold start or a web refresh).
- Query params are fields on the route class; keep them few and explicit.
- After adding/moving a route: run `melos build_runner` (or keep watch running). A missing `$XRoute` mixin means the class isn't in the tree in `app_routes.dart` yet.
- Page transitions are set once in the theme (`pageTransitionsTheme`), not per route, unless a route really needs its own (`buildPage` returning a `CustomTransitionPage`).

## Localization (slang)

- `slang` + `slang_flutter`, configured in `domownik_flutter/slang.yaml`. Base locale Polish; English must have every key.
- One file per feature namespace: `i18n/pl/notes.i18n.json`, `i18n/en/notes.i18n.json`. Shared strings (buttons, errors) in the `common` namespace.
- Access via the generated global `t`, no `BuildContext` needed: `t.notes.emptyPlaceholder`, `t.notes.count(n: notes.length)`. Inside widgets that must rebuild on locale change use `context.t` (`final t = context.t;`).
- Keys are camelCase. No sentence concatenation: use parameters (`"Hi {name}"`), plurals (`"count(param=n)": {"one": "...", "few": "...", "many": "..."}`, Polish needs few/many) and rich text instead.
- After editing: `dart run slang`, then `dart run slang analyze --fail-missing --fail-unused` must pass (`melos slang` does both).
- Locale is global state: change it only through `providers/settings_provider.dart`, which calls `LocaleSettings.setLocale`.

## Error handling & logging

- Catch specific exceptions first (`ServerpodClientException`, …), then `Exception`. Never swallow silently.
- Unexpected errors → Sentry (via `core/sentry.dart`). Log through `appLogger` from `core/logger.dart` (talker), not `print`.
- Never log personal data (emails, tokens, note contents).

## Testing

- Mirror `lib/` under `test/`. Shared fakes and pump helpers in `test/testing/` (`createContainer`).
- Unit tests for `utils/`, providers and repositories; widget tests for screens with `spot`; hooks tested via a small `HookBuilder` harness.
- Override providers instead of mocking HTTP:

```dart
final container = createContainer(
  overrides: [notesRepositoryProvider.overrideWith(FakeNotesRepository.new)],
);
```

- Fixed dates in tests via `withClock(Clock.fixed(DateTime(2026, 10, 17, 12)), ...)`; code under test uses `clock.now()`.
- Sync code: test against a temporary SQLite session, including offline write → reconnect → merged.
- Server endpoints: Serverpod test tools (`withServerpod`). Tests use an embedded PostgreSQL (`config/test.yaml` sets `dataPath`), no Docker.

## Commands

Run from the repo root unless noted. Use the pinned SDK (`fvm use`, or `.fvm/flutter_sdk/bin` first on `PATH`).

```bash
scripts/generate_passwords.sh   # once per clone: local server secrets (gitignored)
cp domownik_flutter/example.env domownik_flutter/.env
dart run husky install          # once per clone: git hooks (commitlint, dart analyze)
mason get                       # once per clone: bricks

serverpod start                 # in domownik_server: server + app + codegen + hot reload; press M for migrations

flutter pub get                 # whole pub workspace
melos build_runner              # riverpod / freezed / go_router / envied / flutter_gen / forms / widgetbook (+ dart format)
melos slang                     # translations + missing/unused key check
melos analyze                   # dart analyze --fatal-infos in every package
melos metrics                   # dart_code_linter: unused files/code, unnecessary nullable params, metrics
melos deps                      # dependency_validator: missing / unused / misplaced dependencies
mason make feature --name <x>   # scaffold a new feature
melos format                    # format check; bricks/ excluded (mustache templates)
scripts/check_imports.sh        # feature isolation rules
melos test                      # flutter tests; `melos test:server` for the server
```

Done means: codegen up to date, analyze clean, formatting clean, import check passes, metrics and deps clean, tests pass.

### Unused code and dependencies (solvro_config)

- `scripts/check_metrics.sh` runs `solvro_config metrics` (`check-unused-files`, `check-unused-code`, `check-unnecessary-nullable`, `analyze`) in every package, with generated code excluded. Thresholds come from `solvro_config`'s `metrics.yaml`; override one under `dart_code_linter: metrics:` in the package's `analysis_options.yaml` only with a reason.
- Fix findings instead of silencing them: delete dead code, make never-null parameters non-nullable. The only accepted suppression is for scaffolding that a planned feature will use (`// ignore_for_file: unused-files, unused-code` with a comment saying so, as in `core/haptics.dart`); remove it with the first use.
- `dependency_validator` reads `dart_dependency_validator.yaml` in the root and in every package. Its `ignore:` lists name packages used only as builders/plugins, packages imported only by generated code, and, in `domownik_flutter`, approved-stack packages installed ahead of use. Remove a package from that last group once code uses it.

## Toolchain notes

These are deliberate; don't "upgrade" them without checking the reason still holds.

- **Flutter 3.50.2 (Dart 3.14), pinned in `.fvmrc` and `domownik_flutter/pubspec.yaml`.**
- **`reactive_forms_generator` comes from git** (master, pinned to a commit in `domownik_flutter/pubspec.yaml`): the analyzer-13 version (8.6.0) isn't published yet ([#220](https://github.com/artflutter/reactive_forms_generator/issues/220)). Switch back to the hosted package once it is.
- **`analyzer` is capped at 13.0.x** (dev dependency of `domownik_flutter`): that generator commit calls `NodeReplacer`, which analyzer 13.1.0 removed. Lift the cap together with the git dependency. `widgetbook_generator` 3.24 caps analyzer below 14 anyway.
- **No `new(...)` constructor syntax** (`unnecessary_type_name_in_constructor` is off): on analyzer 13.0.0 the generators reject primary-constructor syntax ("requires the experimental 'primary-constructors' language feature"), so `dart fix` must not introduce it. Re-check when the analyzer cap goes.
- **`material_ui` is a fork, not a re-export:** its `ThemeData`, `Theme`, `MaterialApp` are different types from the ones in `flutter/material.dart`. Packages still on `flutter/material.dart` don't see our theme (Widgetbook therefore uses a generic `ThemeAddon<ThemeData>`, not `MaterialThemeAddon`). Prefer `flutter/widgets.dart` in our own code; import `material_ui` only where Material types are needed.
- `flutter_driver` is a regular SDK dependency because `lib/driver.dart` imports it; otherwise `dart fix --apply` adds a broken hosted `flutter_driver: any`.
- **`empty_container_bodies` is off** in every package: it rewrites `class A extends B {}` to `class A extends B;`, which analyzer-13.0.0 tooling (generators, `dependency_validator`, `dart_code_linter`) can't parse. Same lifetime as the `new()` rule above.
- `melos build_runner` runs `dart format .` after generating: generators don't follow our 120-column width, and CI checks formatting.
- Analyzer plugins (`riverpod_lint`, `solvro_config`) are configured in the root `analysis_options.yaml`; Dart only reads plugins at the workspace root.
- Widgetbook generator telemetry is disabled in `packages/widgetbook/build.yaml`.

## Git & PRs

- Conventional Commits enforced by commitlint (husky `commit-msg`): `feat(notes): add tag filters`, `fix(sync): close session after cancelling subscription`.
- Scope must be in `commitlint.yaml` → `scope-enum`; scopes = feature folder names plus infrastructure scopes (`app`, `server`, `sync`, `auth`, `theme`, `widgets`, `i18n`, `routes`, `deps`, `ci`, `tooling`, `docs`). New feature → add its scope in the same PR.
- Pre-commit runs `melos analyze` (`dart analyze --fatal-infos` in every package). Don't bypass with `--no-verify`.
- One logical change per PR.
- PR titles must follow Conventional Commits too, with a scope from `scope-enum`: `feat(camera): attach the scanned photo to the record`, not `Attach scanned photos to records`. Squash merges use the PR title as the commit on `main`. Fix the title whenever a PR is opened with another one, also one created from a tool's UI.
- Never commit `.env`, `passwords.yaml`, keystores or git-crypt-protected files.
- Every PR that ships to testers (merged to `main`, which deploys to TestFlight, Google Play and the GitHub releases) bumps `version` in `domownik_flutter/pubspec.yaml`, both parts:
  - the build number after `+` by one, always (stores reject a number they already have);
  - the version string (semver, `0.MINOR.PATCH` while in beta): PATCH for fixes only, MINOR when the PR adds a feature. Testers see this string, so it tells releases apart.
  - Do it in a separate `chore(app): bump version to X+N` commit at the end of the PR.

## When unsure

- Find an existing feature doing something similar and copy its structure.
- Ask before: adding dependencies, changing synced table schemas (affects every device's local DB), touching auth/secrets, breaking the import rules, or changing URL structure (deep links in the wild).
