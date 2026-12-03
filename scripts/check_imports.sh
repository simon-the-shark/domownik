#!/usr/bin/env bash
# Enforces the import rules from AGENTS.md ("Import rules") in domownik_flutter/lib:
#   - features/<a>/… never imports features/<b>/…
#   - app/ and routes/ import a feature only through its barrel (features/<x>/<x>.dart)
#   - shared code (widgets, hooks, providers, core, config, theme, i18n, models, utils) never imports features/, routes/ or app/
#   - nothing outside app/ and routes/ imports routes/; nothing outside app/ imports app/ (routes/ may read bootstrap)
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LIB="$ROOT/domownik_flutter/lib"

python3 - "$LIB" <<'PY'
import os
import re
import sys

lib = os.path.realpath(sys.argv[1])
package = "domownik"
shared = {"widgets", "hooks", "providers", "core", "config", "theme", "i18n", "models", "utils", "gen"}
import_re = re.compile(r"""^\s*(?:import|export)\s+["']([^"']+)["']""", re.MULTILINE)
generated = (".g.dart", ".freezed.dart", ".gform.dart", ".gen.dart")
errors = []


def area(rel):
    return rel.split(os.sep)[0] if os.sep in rel else ""


def resolve(src_dir, uri):
    if uri.startswith("dart:") or (uri.startswith("package:") and not uri.startswith(f"package:{package}/")):
        return None
    if uri.startswith(f"package:{package}/"):
        target = os.path.join(lib, uri[len(f"package:{package}/"):])
    else:
        target = os.path.join(src_dir, uri)
    return os.path.relpath(os.path.realpath(target), lib)


for dirpath, _, files in os.walk(lib):
    for name in files:
        if not name.endswith(".dart") or name.endswith(generated):
            continue
        path = os.path.join(dirpath, name)
        src = os.path.relpath(path, lib)
        src_area = area(src)
        src_feature = src.split(os.sep)[1] if src_area == "features" and src.count(os.sep) >= 2 else None
        with open(path, encoding="utf-8") as handle:
            content = handle.read()
        for uri in import_re.findall(content):
            target = resolve(dirpath, uri)
            if target is None or target.startswith(".."):
                continue
            parts = target.split(os.sep)
            target_area = area(target)
            problem = None
            if target_area == "features" and len(parts) >= 2:
                feature = parts[1]
                is_barrel = len(parts) == 3 and parts[2] == f"{feature}.dart"
                if src_area == "features" and src_feature != feature:
                    problem = f"feature '{src_feature}' imports feature '{feature}'"
                elif src_area in ("app", "routes") and not is_barrel:
                    problem = f"reaches past the barrel of feature '{feature}'"
                elif src_area in shared:
                    problem = "shared code imports a feature"
            elif target_area == "routes" and src_area not in ("app", "routes"):
                problem = "only app/ and routes/ may import routes/"
            elif target_area == "app" and src_area not in ("app", "routes") and src != "main.dart" and src != "driver.dart":
                problem = "only app/, routes/ and main.dart may import app/"
            if problem:
                errors.append(f"lib/{src}: {problem} ({uri})")

if errors:
    print("Import rule violations:")
    print("\n".join(f"  {e}" for e in sorted(errors)))
    sys.exit(1)
print("Import rules OK")
PY
