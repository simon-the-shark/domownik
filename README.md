<img src="assets/icon.svg" width="64" height="64" alt="">

# Domownik

Shared, offline-first household app for two: recipes, shopping list with Cookidoo, medicine cabinet, calendar and tasks, deadlines, expenses and the monthly settlement.

Flutter app + Serverpod 4 backend in one pub workspace. Conventions for humans and agents: [AGENTS.md](AGENTS.md). Design: [docs/design](docs/design/README.md).

| Package | What |
| --- | --- |
| `domownik_flutter` | Flutter app (package `domownik`) |
| `domownik_server` | Serverpod server |
| `domownik_client` | Generated client (do not edit) |
| `packages/widgetbook` | Widgetbook catalogue |

## Setup

Requires [FVM](https://fvm.app) (the repo pins Flutter 3.50.2 in `.fvmrc`; see AGENTS.md → Toolchain notes for why).

```bash
fvm install && fvm use
export PATH="$PWD/.fvm/flutter_sdk/bin:$HOME/.pub-cache/bin:$PATH"
dart pub global activate serverpod_cli 4.2.0
dart pub global activate mason_cli

flutter pub get
dart run husky install
mason get
scripts/generate_passwords.sh
cp domownik_flutter/example.env domownik_flutter/.env

(cd domownik_flutter && dart run slang)
dart run melos run build_runner
```

## Run

```bash
cd domownik_server && serverpod start
```

Starts an embedded PostgreSQL, the server, codegen with hot reload and the Flutter app.

## Checks

```bash
dart run melos format
dart run melos analyze
scripts/check_imports.sh
dart run melos run test
dart run melos run test:server
```
