#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="Frame"
BUNDLE_ID="com.hamdan.frame"
VERSION="2.2.0"
BUILD_NUM="4"
ARCH="$(uname -m)"

PACKAGE_ZIP=true
for arg in "$@"; do
  case "$arg" in
    --package-zip|--zip)
      PACKAGE_ZIP=true
      ;;
    --no-zip)
      PACKAGE_ZIP=false
      ;;
    -h|--help)
      echo "Usage: ./scripts/build_app.sh [--package-zip | --no-zip]"
      echo "  Builds dist/${APP_NAME}.app (v${VERSION}) and packages dist/${APP_NAME}-${VERSION}-macOS-${ARCH}.zip + .sha256"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

DIST_DIR="$ROOT_DIR/dist"
APP_DIR="$DIST_DIR/${APP_NAME}.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

echo "🔨 Building ${APP_NAME} v${VERSION} (${BUILD_NUM}, release)..."
cd "$ROOT_DIR"
swift build -c release

BIN_PATH="$(swift build -c release --show-bin-path)/${APP_NAME}"
if [[ ! -f "$BIN_PATH" ]]; then
  echo "❌ Compiled binary not found at $BIN_PATH"
  exit 1
fi

echo "📦 Assembling ${APP_NAME}.app bundle..."
rm -rf "$APP_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

cp "$BIN_PATH" "$MACOS_DIR/$APP_NAME"
chmod +x "$MACOS_DIR/$APP_NAME"

echo "🎨 Generating Frosted Ceramic Frame icon..."
swift "$ROOT_DIR/scripts/generate_icon.swift" "$RESOURCES_DIR/AppIcon.icns"

cat > "$CONTENTS_DIR/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundleDisplayName</key>
    <string>${APP_NAME}</string>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>${BUNDLE_ID}</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleLocalizations</key>
    <array>
        <string>en</string>
        <string>ar</string>
        <string>tr</string>
        <string>de</string>
        <string>zh-Hans</string>
        <string>es</string>
        <string>fr</string>
        <string>ja</string>
    </array>
    <key>CFBundleName</key>
    <string>${APP_NAME}</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>${VERSION}</string>
    <key>CFBundleVersion</key>
    <string>${BUILD_NUM}</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.video</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSHumanReadableCopyright</key>
    <string>Copyright © 2026 Hamdan. MIT License.</string>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
    <key>NSSupportsAutomaticGraphicsSwitching</key>
    <true/>
    <key>NSAppTransportSecurity</key>
    <dict>
        <key>NSAllowsArbitraryLoads</key>
        <true/>
    </dict>
</dict>
</plist>
EOF

echo "🔏 Ad-hoc codesigning ${APP_NAME}.app..."
codesign --force --deep --sign - "$APP_DIR"
codesign --verify --deep --strict "$APP_DIR"

echo "✅ Built ${APP_DIR}"

if [[ "$PACKAGE_ZIP" == true ]]; then
  ZIP_NAME="${APP_NAME}-${VERSION}-macOS-${ARCH}.zip"
  ZIP_PATH="$DIST_DIR/$ZIP_NAME"
  SHA_PATH="${ZIP_PATH}.sha256"

  echo "🗜️  Packaging ${ZIP_NAME}..."
  rm -f "$ZIP_PATH" "$SHA_PATH"
  ditto -c -k --sequesterRsrc --keepParent "$APP_DIR" "$ZIP_PATH"
  (cd "$DIST_DIR" && shasum -a 256 "$ZIP_NAME" > "${ZIP_NAME}.sha256")
  echo "✅ Packaged ${ZIP_PATH}"
  echo "🔐 SHA-256: $(cat "$SHA_PATH")"
fi
