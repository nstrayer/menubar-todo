#!/bin/bash
set -e

# Configuration
APP_NAME="MenubarTodo"
SCHEME="MenubarTodo"
VERSION=$(grep -A1 "MARKETING_VERSION" MenubarTodo.xcodeproj/project.pbxproj | head -1 | grep -o '[0-9.]*')
VERSION=${VERSION:-1.0}
DMG_NAME="${APP_NAME}-${VERSION}"

# Directories
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
BUILD_DIR="${PROJECT_DIR}/build"
RELEASE_DIR="${BUILD_DIR}/Release"
DMG_DIR="${BUILD_DIR}/dmg"

cd "$PROJECT_DIR"

echo "==> Cleaning previous build..."
rm -rf "$BUILD_DIR"
mkdir -p "$RELEASE_DIR" "$DMG_DIR"

echo "==> Building ${APP_NAME} (Release)..."
xcodebuild -scheme "$SCHEME" \
    -configuration Release \
    -derivedDataPath "$BUILD_DIR/DerivedData" \
    -archivePath "$BUILD_DIR/${APP_NAME}.xcarchive" \
    archive \
    CODE_SIGN_IDENTITY="-" \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGNING_ALLOWED=NO

# Find the built app (in archive's Products/Applications folder)
APP_PATH=$(find "$BUILD_DIR/${APP_NAME}.xcarchive/Products/Applications" -name "*.app" -type d 2>/dev/null | head -1)

# Fallback: search DerivedData if not found in archive
if [ -z "$APP_PATH" ]; then
    APP_PATH=$(find "$BUILD_DIR/DerivedData" -name "*.app" -type d | head -1)
fi

if [ -z "$APP_PATH" ]; then
    echo "Error: Could not find built .app"
    exit 1
fi

echo "==> Found app at: $APP_PATH"

# Copy app to DMG staging directory
cp -R "$APP_PATH" "$DMG_DIR/"

# Create symlink to Applications folder
ln -s /Applications "$DMG_DIR/Applications"

echo "==> Creating DMG..."
DMG_PATH="${BUILD_DIR}/${DMG_NAME}.dmg"

# Remove existing DMG if present
rm -f "$DMG_PATH"

# Create DMG using hdiutil
hdiutil create -volname "$APP_NAME" \
    -srcfolder "$DMG_DIR" \
    -ov -format UDZO \
    "$DMG_PATH"

echo "==> DMG created successfully!"
echo "    Location: $DMG_PATH"
echo ""
echo "==> Opening build folder..."
open "$BUILD_DIR"
