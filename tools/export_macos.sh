#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
mkdir -p dist
touch dist/.gdignore

GODOT_BIN="${GODOT_BIN:-godot}"
VERSION="${VERSION:-0.4.3}"
APP="dist/RedmondRunaround.app"
ARCHIVE="dist/RedmondRunaround-v${VERSION}-macos-arm64.zip"

"$GODOT_BIN" --headless --path . --editor --quit
"$GODOT_BIN" --headless --path . --export-release "macOS ARM64" "$APP"

if command -v codesign >/dev/null 2>&1; then
  codesign --force --deep --sign - "$APP"
fi

rm -f "$ARCHIVE"
ditto -c -k --keepParent "$APP" "$ARCHIVE"
echo "Created $ARCHIVE"
