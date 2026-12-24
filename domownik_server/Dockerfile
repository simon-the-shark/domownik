# Build from the project root with:
# docker build -f domownik_server/Dockerfile .

# Build stage
FROM dart:3.14 AS build

# Must match the serverpod version in domownik_server/pubspec.yaml.
ARG SERVERPOD_VERSION=4.2.0

# Create a minimal workspace that preserves locked server dependency versions.
WORKDIR /app
COPY pubspec.lock .
COPY domownik_server domownik_server
# Generated code is not committed; `serverpod generate` also writes the client, so it needs its folder.
COPY domownik_client domownik_client
# Before anything is generated: the same hash as from a fresh checkout (`serverVersion.current` answers with it).
COPY scripts/server_version.sh scripts/server_version.sh
RUN sh scripts/server_version.sh > /tmp/version.txt && cp /tmp/version.txt domownik_server/version.txt && cat /tmp/version.txt
RUN printf '%s\n' \
  'name: _' \
  'environment:' \
  '  sdk: ^3.14.0' \
  'workspace:' \
  '  - domownik_server' \
  > pubspec.yaml
RUN dart pub get

# Generate the Serverpod code (lib/src/generated, ignored by git). CI=true skips the CLI's "is Flutter installed"
# check (generating the server needs only Dart) and its analytics.
RUN dart install serverpod_cli@$SERVERPOD_VERSION
WORKDIR /app/domownik_server
RUN CI=true /root/.local/state/Dart/install/bin/serverpod generate

# Compile the server executable.
# The launcher finds its snapshot by name (bin/main -> lib/libdartaotmain.so), so it keeps the name main.
RUN dart build cli --target bin/main.dart --output build

# Add a fallback for the copy of possibly missing directories.
RUN mkdir -p config web migrations

# Final stage
FROM alpine:latest
WORKDIR /app

# Environment variables
ENV runmode=production
ENV serverid=default
ENV logging=normal
ENV role=monolith

# Copy runtime dependencies
COPY --from=build /runtime/ /

# Copy compiled server executable and native libraries
COPY --from=build /app/domownik_server/build/bundle/ ./

# Copy configuration files and resources
COPY --from=build /app/domownik_server/config/ config/
COPY --from=build /app/domownik_server/web/ web/
COPY --from=build /app/domownik_server/migrations/ migrations/

# This file is required to enable the endpoint log filter in Insights.
COPY --from=build /app/domownik_server/lib/src/generated/protocol.yaml lib/src/generated/protocol.yaml

COPY --from=build /app/domownik_server/version.txt version.txt

# Expose ports
EXPOSE 8080
EXPOSE 8081
EXPOSE 8082

# Define the entrypoint command
ENTRYPOINT ./bin/main --mode=$runmode --server-id=$serverid --logging=$logging --role=$role
