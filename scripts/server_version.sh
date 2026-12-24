#!/usr/bin/env sh
# Prints the version of the server's sources: a hash of what the server image is built from. The Dockerfile stores it in
# the image and `serverVersion.current` answers with it, so CD knows when the server it is about to ship the apps for is
# running (scripts/wait_for_server.sh). Skips what is secret, generated or only for development, like .dockerignore, so a
# checkout and the Docker context give the same hash.
#
# Usage: scripts/server_version.sh [repo root]
set -eu
cd "${1:-.}"

{
  echo pubspec.lock
  find domownik_server \
    \( -name .dart_tool -o -name .serverpod -o -name build -o -path domownik_server/test \
       -o -path domownik_server/lib/src/generated -o -path domownik_server/web/app -o -path domownik_server/doc \) -prune \
    -o -type f \
    ! -name .env ! -name passwords.yaml ! -name firebase_service_account_key.json ! -name service-account-key.json \
    ! -name '*.p8' ! -name '*.jks' ! -name '*.keystore' ! -name key.properties ! -name .DS_Store ! -name version.txt \
    -print
} | LC_ALL=C sort | while IFS= read -r file; do
  # The path and the content, but not how sha256sum of this system prints them.
  printf '%s %s\n' "$(sha256sum < "$file" | cut -d' ' -f1)" "$file"
done | sha256sum | cut -c1-16
