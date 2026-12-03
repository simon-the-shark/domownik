#!/usr/bin/env bash
# dart_code_linter checks (bundled with solvro_config) in every workspace package: unused files, unused code,
# unnecessary nullable parameters and metric thresholds (lib/metrics.yaml in solvro_config).
# Generated code is excluded by `solvro_config metrics`. Pass every folder with entry points, or files used only
# from there are reported as unused.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
status=0

check() {
  local package=$1
  shift
  echo "== $package"
  for command in check-unused-files check-unused-code check-unnecessary-nullable analyze; do
    (cd "$ROOT/$package" && dart run solvro_config metrics "$command" "$@" --no-congratulate) || status=1
  done
}

check domownik_flutter lib
check domownik_server lib bin
check domownik_client lib
check packages/widgetbook lib

exit $status
