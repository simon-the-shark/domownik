#!/usr/bin/env bash
# Renders every platform app icon of domownik_flutter from the logo sources in docs/design/brand/.
# Run after changing the logo; commit the PNGs it writes. Needs rsvg-convert and ImageMagick (`brew install librsvg imagemagick`).
#
# Size tiers follow the logo design: the dotted ring needs room, so smaller icons drop detail.
#   >= 192 px  lg   dotted ring, thin dots
#   96–191 px  md   dotted ring, thicker dots
#   58–95 px   sm   no ring, bigger disc
#   < 58 px    xs   disc only
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BRAND="$ROOT/docs/design/brand"
APP="$ROOT/domownik_flutter"
TMP="$(mktemp -d)"
trap 'rm -r "$TMP"' EXIT

for tool in rsvg-convert magick; do
  command -v "$tool" >/dev/null || { echo "Missing $tool (brew install librsvg imagemagick)" >&2; exit 1; }
done

tier() {
  local px=$1
  if ((px >= 192)); then echo lg; elif ((px >= 96)); then echo md; elif ((px >= 58)); then echo sm; else echo xs; fi
}

# render <svg> <px> <out>
render() {
  mkdir -p "$(dirname "$3")"
  rsvg-convert -w "$2" -h "$2" "$1" -o "$3"
}

# Full-bleed square, no transparency (iOS rejects alpha; launchers apply their own mask).
square() {
  local px=$1 out=$2
  render "$BRAND/icon-square-$(tier "$px").svg" "$px" "$TMP/sq.png"
  mkdir -p "$(dirname "$out")"
  magick "$TMP/sq.png" -background "#FFFCF5" -alpha remove -alpha off "$out"
}

# Rounded tile with transparent corners.
rounded() { render "$BRAND/icon-rounded-$(tier "$1").svg" "$1" "$2"; }

# Mark only, padded for a mask: <svg source> <px> <out> <viewBox>. The mark tier follows the visible size.
padded_mark() {
  local src=$1 px=$2 out=$3 viewbox=$4
  sed -e "s|viewBox=\"[^\"]*\"|viewBox=\"$viewbox\"|" -e 's|<rect [^>]*/>||' "$src" >"$TMP/mark.svg"
  render "$TMP/mark.svg" "$px" "$out"
}

echo "iOS"
IOS="$APP/ios/Runner/Assets.xcassets/AppIcon.appiconset"
python3 - "$IOS/Contents.json" <<'PY' >"$TMP/ios.txt"
import json, sys
for image in json.load(open(sys.argv[1]))["images"]:
    size = float(image["size"].split("x")[0])
    scale = int(image["scale"].rstrip("x"))
    print(round(size * scale), image["filename"])
PY
sort -u "$TMP/ios.txt" | while read -r px file; do square "$px" "$IOS/$file"; done

echo "Android"
RES="$APP/android/app/src/main/res"
for density in mdpi:1 hdpi:1.5 xhdpi:2 xxhdpi:3 xxxhdpi:4; do
  name=${density%%:*}
  scale=${density##*:}
  legacy=$(python3 -c "print(round(48 * $scale))")
  layer=$(python3 -c "print(round(108 * $scale))")
  # Visible part of an adaptive icon is ~72 of 108 dp, so the tier follows two thirds of the layer.
  visible=$(python3 -c "print(round(72 * $scale))")
  rounded "$legacy" "$RES/mipmap-$name/ic_launcher.png"
  # Mark inside the 66 dp safe zone of the 108 dp layer.
  padded_mark "$BRAND/icon-square-$(tier "$visible").svg" "$layer" "$RES/drawable-$name/ic_launcher_foreground.png" "-60 -60 320 320"
  padded_mark "$BRAND/mark-mono.svg" "$layer" "$RES/drawable-$name/ic_launcher_monochrome.png" "-60 -60 320 320"
done

echo "Web"
WEB="$APP/web"
render "$BRAND/icon-rounded-xs.svg" 32 "$WEB/favicon.png"
rounded 192 "$WEB/icons/Icon-192.png"
rounded 512 "$WEB/icons/Icon-512.png"
square 180 "$WEB/icons/apple-touch-icon.png"
# Maskable: the mark must stay inside the central 80 % circle.
for px in 192 512; do
  padded_mark "$BRAND/icon-square-lg.svg" "$px" "$TMP/maskable.png" "-30 -30 260 260"
  magick "$TMP/maskable.png" -background "#FFFCF5" -alpha remove -alpha off "$WEB/icons/Icon-maskable-$px.png"
done

echo "macOS"
MAC="$APP/macos/Runner/Assets.xcassets/AppIcon.appiconset"
# Apple's grid: the tile takes 824 of 1024 px, centred, with transparent margin.
for px in 16 32 64 128 256 512 1024; do
  tile=$(python3 -c "print(round($px * 824 / 1024))")
  rounded "$tile" "$TMP/mac.png"
  magick "$TMP/mac.png" -background none -gravity center -extent "${px}x${px}" "$MAC/app_icon_$px.png"
done

echo "Windows"
frames=()
for px in 16 24 32 48 64 128 256; do
  rounded "$px" "$TMP/win_$px.png"
  frames+=("$TMP/win_$px.png")
done
magick "${frames[@]}" "$APP/windows/runner/resources/app_icon.ico"

echo "README"
cp "$BRAND/icon-rounded-lg.svg" "$ROOT/assets/icon.svg"

echo "Done"
