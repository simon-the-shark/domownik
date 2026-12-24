#!/usr/bin/env bash
# Waits until the server at $1 runs the sources of this checkout, or of the newest main (another push may have been
# deployed meanwhile). Coolify builds the server after the push on its own; an app that needs a newer server must not
# reach the testers first.
#
# Usage: scripts/wait_for_server.sh https://api.example.com [minutes]
set -euo pipefail
cd "$(dirname "$0")/.."

url="${1%/}"
minutes="${2:-30}"
expected=$(scripts/server_version.sh)
deadline=$((SECONDS + minutes * 60))

newest_main() {
  local dir
  git fetch --quiet --depth 1 origin main 2> /dev/null || return 0
  dir=$(mktemp -d)
  git archive FETCH_HEAD pubspec.lock domownik_server | tar -x -C "$dir"
  scripts/server_version.sh "$dir"
  rm -rf "$dir"
}

echo "Waiting for the server version $expected (at most $minutes min)"
while :; do
  running=$(curl -fsS --max-time 15 -X POST -H 'Content-Type: application/json' -d '{}' "$url/serverVersion/current" \
    2> /dev/null | tr -d '"\r\n ' || true)
  if [ "$running" = "$expected" ]; then echo "The server runs it."; exit 0; fi
  if [ -n "$running" ] && [ "$running" = "$(newest_main)" ]; then echo "The server runs the newest main."; exit 0; fi
  if [ "$SECONDS" -ge "$deadline" ]; then
    echo "::error::The server still runs '${running:-no known version}' instead of $expected. Check the deployment in" \
      "Coolify (is Automatic Deployment on?), then re-run the failed jobs."
    exit 1
  fi
  sleep "${WAIT_SECONDS:-20}"
done
