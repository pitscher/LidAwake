#!/bin/bash
# Builds applet.icns from LidAwake-1024.png and puts it into LidAwake.app.
# Run it again after re-exporting the app from Script Editor, which restores the stock applet icon.
#
#   artwork/apply-icon.sh [path/to/LidAwake.app]
#
# Two things here are not obvious:
# - A Script Editor applet carries the stock icon in Assets.car, named by CFBundleIconName. On macOS 26 that wins over
#   applet.icns, so both are removed.
# - The 16x16 and 32x32 @1x images are left out of the .icns on purpose. With them present, macOS 26 shrinks the icon
#   onto a grey plate at those sizes on non-Retina displays; without them it scales the @2x images and shows it full size.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
app="${1:-$here/../LidAwake.app}"
src="$here/LidAwake-1024.png"
res="$app/Contents/Resources"
[ -d "$res" ] || { echo "not an app bundle: $app" >&2; exit 1; }

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
set="$work/applet.iconset"
mkdir "$set"
for s in 16 32 128 256 512; do
  if [ "$s" -gt 32 ]; then sips -z "$s" "$s" "$src" --out "$set/icon_${s}x${s}.png" >/dev/null; fi
  sips -z $((s * 2)) $((s * 2)) "$src" --out "$set/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$set" -o "$work/applet.icns"

cp "$work/applet.icns" "$res/applet.icns"
rm -f "$res/Assets.car"
/usr/libexec/PlistBuddy -c "Delete :CFBundleIconName" "$app/Contents/Info.plist" 2>/dev/null || true
touch "$app"
echo "icon applied to $app"
