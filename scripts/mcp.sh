#!/usr/bin/env bash
# Starts an MCP server (from .mcp.json / .cursor/mcp.json) with the FVM-pinned SDK first on PATH.
# Without it, clients use whatever `dart` is global: the serverpod CLI, activated with the pinned Dart, then fails
# with "Can't load Kernel binary", and `dart mcp-server` comes from an older SDK.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
if [[ -x "$ROOT/.fvm/flutter_sdk/bin/dart" ]]; then
  export PATH="$ROOT/.fvm/flutter_sdk/bin:$PATH"
fi
# Global executables (serverpod_cli) live here.
export PATH="$PATH:$HOME/.pub-cache/bin"
exec "$@"
