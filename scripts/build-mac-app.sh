#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# PVZ Fusion macOS Apple Silicon App & DMG Builder (Alpha 0.1)
# Builds a self-contained macOS .app bundle from a Windows PVZ Fusion folder/zip
# ==============================================================================

VERSION="0.2.0-alpha"
APP_NAME="PVZ Fusion 4.2 Español"
WINE_URL="https://github.com/Gcenx/macOS_Wine_builds/releases/download/11.23/wine-staging-11.23-macos-x64.tar.xz"
DXVK_URL="https://github.com/Gcenx/DXVK-macOS/releases/download/v1.10.3-20230507-repack/dxvk-macOS-async-v1.10.3-20230507-repack.tar.gz"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BUILD_DIR="$REPO_ROOT/build"
DIST_DIR="$REPO_ROOT/dist"

usage() {
  echo "Uso / Usage:"
  echo "  $0 <ruta-a-carpeta-o-zip-de-PC_PVZ-Fusion> [--dmg]"
  echo ""
  echo "Ejemplo / Example:"
  echo "  $0 ../PC_PVZ-Fusion-4.2 --dmg"
  exit 1
}

[ $# -lt 1 ] && usage
GAME_INPUT="$1"
MAKE_DMG="${2:-}"

command -v swiftc >/dev/null || { echo "Error: Xcode Command Line Tools (swiftc) required."; exit 1; }
command -v curl >/dev/null || { echo "Error: curl required."; exit 1; }
command -v iconutil >/dev/null || { echo "Error: iconutil required."; exit 1; }

mkdir -p "$BUILD_DIR" "$DIST_DIR"

# 1. Resolve game folder (directory or .zip)
if [ -d "$GAME_INPUT" ]; then
  GAME_SRC="$GAME_INPUT"
elif [ -f "$GAME_INPUT" ] && [[ "$GAME_INPUT" == *.zip ]]; then
  echo "==> Extrayendo ZIP del juego..."
  rm -rf "$BUILD_DIR/game_unzip"
  mkdir -p "$BUILD_DIR/game_unzip"
  ditto -xk "$GAME_INPUT" "$BUILD_DIR/game_unzip"
  EXE_FOUND="$(find "$BUILD_DIR/game_unzip" -name "PlantsVsZombiesRH.exe" -maxdepth 3 | head -n 1)"
  [ -z "$EXE_FOUND" ] && { echo "Error: PlantsVsZombiesRH.exe not found inside zip."; exit 1; }
  GAME_SRC="$(dirname "$EXE_FOUND")"
else
  echo "Error: '$GAME_INPUT' is not a valid directory or .zip file."
  exit 1
fi

# 2. Download Wine 11.23 Staging (macOS) & DXVK-macOS Async if not cached
if [ ! -f "$BUILD_DIR/wine-staging-11.23.tar.xz" ]; then
  echo "==> Descargando Wine 11.23 Staging (Gcenx)..."
  curl -fL --progress-bar -o "$BUILD_DIR/wine-staging-11.23.tar.xz" "$WINE_URL"
fi

if [ ! -f "$BUILD_DIR/dxvk-macos.tar.gz" ]; then
  echo "==> Descargando DXVK-macOS Async..."
  curl -fL --progress-bar -o "$BUILD_DIR/dxvk-macos.tar.gz" "$DXVK_URL"
fi

# 3. Extract runtimes
if [ ! -d "$BUILD_DIR/wine_ext/Wine Staging.app" ]; then
  echo "==> Extrayendo Wine 11.23..."
  mkdir -p "$BUILD_DIR/wine_ext"
  tar -xf "$BUILD_DIR/wine-staging-11.23.tar.xz" -C "$BUILD_DIR/wine_ext"
fi

if [ ! -d "$BUILD_DIR/dxvk_ext" ]; then
  echo "==> Extrayendo DXVK-macOS..."
  mkdir -p "$BUILD_DIR/dxvk_ext"
  tar -xzf "$BUILD_DIR/dxvk-macos.tar.gz" -C "$BUILD_DIR/dxvk_ext"
fi

# 4. Build AppIcon.icns from assets/icon.png
echo "==> Generando AppIcon.icns..."
ICONSET="$BUILD_DIR/AppIcon.iconset"
rm -rf "$ICONSET"
mkdir -p "$ICONSET"
for sz in 16 32 128 256 512; do
  sips -z $sz $sz "$REPO_ROOT/assets/icon.png" --out "$ICONSET/icon_${sz}x${sz}.png" >/dev/null
  sz2=$((sz * 2))
  sips -z $sz2 $sz2 "$REPO_ROOT/assets/icon.png" --out "$ICONSET/icon_${sz}x${sz}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$BUILD_DIR/AppIcon.icns"

# 5. Assemble .app bundle
APP_OUT="$DIST_DIR/$APP_NAME.app"
echo "==> Ensamblando $APP_OUT..."
rm -rf "$APP_OUT"
mkdir -p "$APP_OUT/Contents/MacOS" "$APP_OUT/Contents/Resources/dxvk/x64" "$APP_OUT/Contents/Resources/dxvk/x32"

cp -Rc "$BUILD_DIR/wine_ext/Wine Staging.app/Contents/Resources/wine" "$APP_OUT/Contents/Resources/wine"
rm -rf "$APP_OUT/Contents/Resources/wine/share/wine/gecko" "$APP_OUT/Contents/Resources/wine/share/wine/mono"

DXVK_ROOT="$(find "$BUILD_DIR/dxvk_ext" -type d -name "x64" | head -n 1)"
cp -f "$DXVK_ROOT/"*.dll "$APP_OUT/Contents/Resources/dxvk/x64/"
cp -f "$(dirname "$DXVK_ROOT")/x32/"*.dll "$APP_OUT/Contents/Resources/dxvk/x32/"

cp -Rc "$GAME_SRC" "$APP_OUT/Contents/Resources/game"
chmod -R u+w "$APP_OUT/Contents/Resources/game"
if [ -f "$APP_OUT/Contents/Resources/game/version.dll" ] && [ -f "$REPO_ROOT/scripts/patch-version-dll.py" ]; then
  echo "==> Aplicando parche de estabilidad a version.dll (fix crash al volver al menú)..."
  python3 "$REPO_ROOT/scripts/patch-version-dll.py" "$APP_OUT/Contents/Resources/game/version.dll"
fi
rm -f "$APP_OUT/Contents/Resources/game/PvZ_Hook.log"
find "$APP_OUT" -name ".DS_Store" -delete

cp -f "$BUILD_DIR/AppIcon.icns" "$APP_OUT/Contents/Resources/AppIcon.icns"

cat << PLIST > "$APP_OUT/Contents/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>es</string>
    <key>CFBundleDisplayName</key>
    <string>$APP_NAME</string>
    <key>CFBundleExecutable</key>
    <string>PVZFusion</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.pvzfusion.macos.v42</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$VERSION</string>
    <key>CFBundleVersion</key>
    <string>0.2.0</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.strategy-games</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSHumanReadableCopyright</key>
    <string>Plants vs. Zombies Fusion 4.2 Español — macOS Apple Silicon Wrapper (Alpha 0.2)</string>
    <key>NSSupportsAutomaticGraphicsSwitching</key>
    <false/>
</dict>
</plist>
PLIST

# 6. Compile native Apple Silicon (arm64) Swift launcher
echo "==> Compilando lanzador nativo Apple Silicon (arm64)..."
swiftc -O -target arm64-apple-macos13.0 \
  "$REPO_ROOT/src/PVZFusionLauncher.swift" \
  -o "$APP_OUT/Contents/MacOS/PVZFusion"
chmod +x "$APP_OUT/Contents/MacOS/PVZFusion"
codesign --force --sign - "$APP_OUT/Contents/MacOS/PVZFusion"
xattr -cr "$APP_OUT"

echo "==> ¡Listo! App creada en: $APP_OUT ($(du -sh "$APP_OUT" | awk '{print $1}'))"

# 7. Optional DMG creation
if [ "$MAKE_DMG" = "--dmg" ]; then
  DMG_OUT="$DIST_DIR/PVZ-Fusion-4.2-Espanol-macOS-AppleSilicon-alpha-0.2.dmg"
  STAGE="$BUILD_DIR/dmg_stage"
  rm -rf "$STAGE" "$DMG_OUT"
  mkdir -p "$STAGE"
  cp -Rc "$APP_OUT" "$STAGE/$APP_NAME.app"
  ln -s /Applications "$STAGE/Applications"
  echo "==> Empaquetando DMG (ULFO/LZFSE)..."
  hdiutil create -volname "$APP_NAME (Apple Silicon)" -srcfolder "$STAGE" -ov -format ULFO "$DMG_OUT"
  rm -rf "$STAGE"
  echo "==> DMG generado: $DMG_OUT ($(ls -lh "$DMG_OUT" | awk '{print $5}'))"
  shasum -a 256 "$DMG_OUT"
fi
