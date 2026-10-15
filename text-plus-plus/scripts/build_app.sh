#!/bin/bash
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$DIR"

APP_NAME="Text++"
BUNDLE_DIR="build/${APP_NAME}.app"
CONTENTS_DIR="${BUNDLE_DIR}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"

echo "==> [1/4] Ensuring directories..."
mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

echo "==> [2/4] Compiling Swift source with optimizations (-O)..."
swiftc -O \
    -module-cache-path /tmp/clang-cache \
    -Xcc -fmodules-cache-path=/tmp/clang-cache \
    Sources/TextPlusPlus/Models/*.swift \
    Sources/TextPlusPlus/Views/*.swift \
    Sources/TextPlusPlus/Syntax/*.swift \
    Sources/TextPlusPlus/Controllers/*.swift \
    Sources/TextPlusPlus/App/*.swift \
    Sources/TextPlusPlus/main.swift \
    -o "${MACOS_DIR}/TextPlusPlus"

echo "==> [3/4] Copying bundle resources and Info.plist..."
cp Resources/Info.plist "${CONTENTS_DIR}/Info.plist"
if [ -f Resources/AppIcon.icns ]; then
    cp Resources/AppIcon.icns "${RESOURCES_DIR}/AppIcon.icns"
fi

echo "==> [4/4] Signing application bundle (ad-hoc)..."
codesign --force --deep --sign - "${BUNDLE_DIR}"

LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
if [ -x "$LSREGISTER" ]; then
    echo "==> Registering with macOS LaunchServices..."
    "$LSREGISTER" -f "${BUNDLE_DIR}" 2>/dev/null || true
fi

echo "=================================================="
echo "  Success! Application created at:"
echo "  ${DIR}/${BUNDLE_DIR}"
echo "=================================================="

if [ "$1" == "--run" ] || [ "$1" == "-r" ]; then
    echo "==> Launching ${APP_NAME}..."
    open "${BUNDLE_DIR}"
fi

