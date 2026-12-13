#!/bin/bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_DIR="$ROOT_DIR/Build/Keep Awake.app"
CONTENTS_DIR="$APP_DIR/Contents"

cd "$ROOT_DIR"
BIN_DIR="$(swift build -c release --arch arm64 --show-bin-path)"
swift build -c release --arch arm64 --product KeepAwake \
    -Xlinker -rpath -Xlinker @executable_path/../Frameworks

if [[ -d "$APP_DIR" ]]; then
    rm -r "$APP_DIR"
fi

SPARKLE_FRAMEWORK="$(find "$ROOT_DIR/.build/artifacts" -type d \
    -path '*/Sparkle.xcframework/macos-arm64_x86_64/Sparkle.framework' -print -quit)"
if [[ -z "$SPARKLE_FRAMEWORK" ]]; then
    printf 'Sparkle.framework not found in SwiftPM artifacts\n' >&2
    exit 1
fi

mkdir -p "$CONTENTS_DIR/MacOS" "$CONTENTS_DIR/Resources" "$CONTENTS_DIR/Frameworks"
iconutil -c icns "$ROOT_DIR/Resources/KeepAwake.iconset" -o "$ROOT_DIR/Resources/KeepAwake.icns"
cp "$BIN_DIR/KeepAwake" "$CONTENTS_DIR/MacOS/KeepAwake"
cp "$ROOT_DIR/SupportFiles/KeepAwake-Info.plist" "$CONTENTS_DIR/Info.plist"
cp "$ROOT_DIR/Resources/KeepAwake.icns" "$CONTENTS_DIR/Resources/KeepAwake.icns"
cp "$ROOT_DIR/Resources/MenuBarIcon.png" "$CONTENTS_DIR/Resources/MenuBarIcon.png"
ditto "$SPARKLE_FRAMEWORK" "$CONTENTS_DIR/Frameworks/Sparkle.framework"
chmod +x "$CONTENTS_DIR/MacOS/KeepAwake"
codesign --force --deep --sign - "$APP_DIR"
codesign --verify --deep --strict "$APP_DIR"

VERSION="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$CONTENTS_DIR/Info.plist")"
ZIP_PATH="$ROOT_DIR/Build/KeepAwake-$VERSION-macos-arm64.zip"
rm -f "$ZIP_PATH"
ditto -c -k --sequesterRsrc --keepParent "$APP_DIR" "$ZIP_PATH"

printf 'Built: %s\n' "$APP_DIR"
printf 'Archive: %s\n' "$ZIP_PATH"
