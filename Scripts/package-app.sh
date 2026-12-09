#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="$ROOT_DIR/Build/Keep Awake.app"
CONTENTS_DIR="$APP_DIR/Contents"

cd "$ROOT_DIR"
BIN_DIR="$(swift build -c release --arch arm64 --show-bin-path)"
swift build -c release --arch arm64 --product KeepAwake

if [[ -d "$APP_DIR" ]]; then
    rm -r "$APP_DIR"
fi

mkdir -p "$CONTENTS_DIR/MacOS" "$CONTENTS_DIR/Resources"
iconutil -c icns "$ROOT_DIR/Resources/KeepAwake.iconset" -o "$ROOT_DIR/Resources/KeepAwake.icns"
cp "$BIN_DIR/KeepAwake" "$CONTENTS_DIR/MacOS/KeepAwake"
cp "$ROOT_DIR/SupportFiles/KeepAwake-Info.plist" "$CONTENTS_DIR/Info.plist"
cp "$ROOT_DIR/Resources/KeepAwake.icns" "$CONTENTS_DIR/Resources/KeepAwake.icns"
cp "$ROOT_DIR/Resources/MenuBarIcon.png" "$CONTENTS_DIR/Resources/MenuBarIcon.png"
chmod +x "$CONTENTS_DIR/MacOS/KeepAwake"
codesign --force --sign - "$APP_DIR"

printf 'Built: %s\n' "$APP_DIR"
