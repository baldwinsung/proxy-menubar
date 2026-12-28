#!/bin/bash
# build.sh — build ProxyMenuBar from source and install to /Applications.
# Needs Xcode. Most people should use the release one-liner in the README.
set -euo pipefail
cd "$(dirname "$0")"

APP="ProxyMenuBar"
rm -rf ~/Library/Developer/Xcode/DerivedData/$APP-*

# Build number = git commit count, same as the GitHub releases (v1.2.<N>),
# so "Check for Updates…" compares like with like.
echo "🔨 Building $APP…"
xcodebuild \
    -project "$APP.xcodeproj" \
    -scheme "$APP" \
    -configuration Release \
    -derivedDataPath build \
    CURRENT_PROJECT_VERSION="$(git rev-list --count HEAD 2>/dev/null || echo 0)" \
    build

ditto -c -k --keepParent "build/Build/Products/Release/$APP.app" "build/$APP.zip"
shasum -a 256 "build/$APP.zip" > "build/$APP.zip.sha256"
./install.sh --zip "build/$APP.zip" --sha256 "build/$APP.zip.sha256"

echo ""
echo "🔐 Browsers (Chrome, Firefox, …) need Local Network permission to reach a LAN proxy;"
echo "   it can't be granted from a script. Check or change it here:"
echo "   System Settings → Privacy & Security → Local Network"
