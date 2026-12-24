#!/usr/bin/env bash
# Signs the Windows installer and writes the appcast, the file in which WinSparkle looks for a new version.
#   WINDOWS_UPDATE_KEY=<PEM> scripts/windows_appcast.sh <installer> <version+build> <download url> <appcast.xml>
# Stops when the key is not the one built into the app: such an update would be refused on every computer.
set -euo pipefail

installer=$1
version=$2
url=$3
appcast=$4
runner_rc="$(dirname "$0")/../domownik_flutter/windows/runner/Runner.rc"

if [ -z "${WINDOWS_UPDATE_KEY:-}" ]; then
  echo "::error::Missing the WINDOWS_UPDATE_KEY secret (docs/release.md, section 7)"
  exit 1
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
(umask 077 && printf '%s\n' "$WINDOWS_UPDATE_KEY" > "$work/key.pem")

# WinSparkle checks a plain Ed25519 signature of the whole file.
openssl pkeyutl -sign -rawin -inkey "$work/key.pem" -in "$installer" -out "$work/signature"

# The public key from the app, with the fixed header that makes 32 bytes of Ed25519 a DER file.
public_key=$(sed -n 's/^EdDSAPub .*{"\(.*\)"}.*/\1/p' "$runner_rc")
{ printf '\x30\x2a\x30\x05\x06\x03\x2b\x65\x70\x03\x21\x00'; printf '%s' "$public_key" | base64 -d; } > "$work/public.der"
openssl pkeyutl -verify -rawin -pubin -keyform DER -inkey "$work/public.der" -in "$installer" -sigfile "$work/signature"

signature=$(base64 < "$work/signature" | tr -d '\r\n')
length=$(wc -c < "$installer" | tr -d ' ')

cat > "$appcast" <<XML
<?xml version="1.0" encoding="utf-8"?>
<rss version="2.0" xmlns:sparkle="http://www.andymatuschak.org/xml-namespaces/sparkle">
  <channel>
    <title>Domownik</title>
    <item>
      <title>Domownik ${version%%+*}</title>
      <pubDate>$(LC_ALL=C date -u "+%a, %d %b %Y %H:%M:%S +0000")</pubDate>
      <sparkle:version>$version</sparkle:version>
      <sparkle:shortVersionString>${version%%+*}</sparkle:shortVersionString>
      <enclosure
        url="$url"
        sparkle:os="windows-x64"
        sparkle:edSignature="$signature"
        sparkle:installerArguments="/SILENT /SUPPRESSMSGBOXES /NORESTART"
        length="$length"
        type="application/octet-stream" />
    </item>
  </channel>
</rss>
XML
