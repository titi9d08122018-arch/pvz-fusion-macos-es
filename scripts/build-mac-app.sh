#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# PVZ Fusion 4.2 macOS Apple Silicon App & DMG Builder (Alpha 0.3)
# Supports:
#   1) Unified bilingual ES + EN (Lite or Enhanced) bundle with deduplicated files
#   2) Legacy single-language Spanish bundle
# ==============================================================================

VERSION="0.3.0-alpha"
BUILD_NUM="0.3.0"
WINE_URL="https://github.com/Gcenx/macOS_Wine_builds/releases/download/11.23/wine-staging-11.23-macos-x64.tar.xz"
DXVK_URL="https://github.com/Gcenx/DXVK-macOS/releases/download/v1.10.3-20230507-repack/dxvk-macOS-async-v1.10.3-20230507-repack.tar.gz"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
BUILD_DIR="$REPO_ROOT/build"
DIST_DIR="$REPO_ROOT/dist"

usage() {
  cat << 'EOF'
Uso / Usage:
  Modo bilingüe ES + EN (recomendado):
    ./scripts/build-mac-app.sh --es <ruta-ES-dir-o-zip> --en <ruta-EN-dir-o-zip> --edition <lite|enhanced> [--dmg]

  Modo solo Español (legado):
    ./scripts/build-mac-app.sh <ruta-ES-dir-o-zip> [--dmg]

Ejemplos / Examples:
  ./scripts/build-mac-app.sh --es ../PC_PVZ-Fusion-4.2 --en ../en_downloads/lite --edition lite --dmg
  ./scripts/build-mac-app.sh --es ../PC_PVZ-Fusion-4.2 --en ../en_downloads/enhanced --edition enhanced --dmg
EOF
  exit 1
}

[ $# -lt 1 ] && usage

ES_INPUT=""
EN_INPUT=""
EDITION="lite"
MAKE_DMG=""

if [[ "$1" != --* ]]; then
  ES_INPUT="$1"
  MAKE_DMG="${2:-}"
else
  while [ $# -gt 0 ]; do
    case "$1" in
      --es) ES_INPUT="${2:-}"; shift 2 ;;
      --en) EN_INPUT="${2:-}"; shift 2 ;;
      --edition) EDITION="${2:-}"; shift 2 ;;
      --dmg) MAKE_DMG="--dmg"; shift ;;
      -h|--help) usage ;;
      *) echo "Argumento desconocido: $1"; usage ;;
    esac
  done
fi

[ -z "$ES_INPUT" ] && usage

EDITION_LOWER="$(echo "$EDITION" | tr '[:upper:]' '[:lower:]')"
case "$EDITION_LOWER" in
  lite) EDITION_LABEL="Lite" ;;
  enhanced) EDITION_LABEL="Enhanced" ;;
  *) echo "Error: --edition debe ser 'lite' o 'enhanced' (recibido: '$EDITION')."; exit 1 ;;
esac

if [ -n "$EN_INPUT" ]; then
  UNIFIED=1
  APP_NAME="PVZ Fusion 4.2 (ES-EN ${EDITION_LABEL})"
  DMG_NAME="PVZ-Fusion-4.2-ES-EN-${EDITION_LABEL}-macOS-AppleSilicon-alpha-0.3.dmg"
else
  UNIFIED=0
  APP_NAME="PVZ Fusion 4.2 Español"
  DMG_NAME="PVZ-Fusion-4.2-Espanol-macOS-AppleSilicon-alpha-0.3.dmg"
fi

command -v swiftc >/dev/null || { echo "Error: Xcode Command Line Tools (swiftc) required."; exit 1; }
command -v python3 >/dev/null || { echo "Error: python3 required."; exit 1; }
command -v curl >/dev/null || { echo "Error: curl required."; exit 1; }
command -v iconutil >/dev/null || { echo "Error: iconutil required."; exit 1; }

mkdir -p "$BUILD_DIR" "$DIST_DIR"

resolve_game_dir() {
  local input_path="$1"
  local unzip_subdir="$2"
  if [ -d "$input_path" ]; then
    echo "$input_path"
  elif [ -f "$input_path" ] && [[ "$input_path" == *.zip ]]; then
    echo "==> Extrayendo ZIP ($input_path)..." >&2
    rm -rf "$BUILD_DIR/$unzip_subdir"
    mkdir -p "$BUILD_DIR/$unzip_subdir"
    ditto -xk "$input_path" "$BUILD_DIR/$unzip_subdir"
    local exe_found
    exe_found="$(find "$BUILD_DIR/$unzip_subdir" -name "PlantsVsZombiesRH.exe" -maxdepth 4 | head -n 1)"
    [ -z "$exe_found" ] && { echo "Error: PlantsVsZombiesRH.exe not found inside $input_path." >&2; exit 1; }
    dirname "$exe_found"
  else
    echo "Error: '$input_path' is not a valid directory or .zip file." >&2
    exit 1
  fi
}

ES_SRC="$(resolve_game_dir "$ES_INPUT" "game_unzip_es")"
if [ "$UNIFIED" -eq 1 ]; then
  EN_SRC="$(resolve_game_dir "$EN_INPUT" "game_unzip_en")"
fi

# 2. Resolve Wine 11.23 Staging & DXVK-macOS Async (prefer local runtime_cache if present)
WINE_SRC=""
DXVK_X64_SRC=""
DXVK_X32_SRC=""

if [ -d "$BUILD_DIR/runtime_cache/wine" ] && [ -d "$BUILD_DIR/runtime_cache/dxvk/x64" ]; then
  echo "==> Reutilizando runtimes Wine 11.23 + DXVK en caché local..."
  WINE_SRC="$BUILD_DIR/runtime_cache/wine"
  DXVK_X64_SRC="$BUILD_DIR/runtime_cache/dxvk/x64"
  DXVK_X32_SRC="$BUILD_DIR/runtime_cache/dxvk/x32"
else
  if [ ! -f "$BUILD_DIR/wine-staging-11.23.tar.xz" ]; then
    echo "==> Descargando Wine 11.23 Staging (Gcenx)..."
    curl -fL --progress-bar -o "$BUILD_DIR/wine-staging-11.23.tar.xz" "$WINE_URL"
  fi
  if [ ! -f "$BUILD_DIR/dxvk-macos.tar.gz" ]; then
    echo "==> Descargando DXVK-macOS Async..."
    curl -fL --progress-bar -o "$BUILD_DIR/dxvk-macos.tar.gz" "$DXVK_URL"
  fi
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
  WINE_SRC="$BUILD_DIR/wine_ext/Wine Staging.app/Contents/Resources/wine"
  DXVK_X64_SRC="$(find "$BUILD_DIR/dxvk_ext" -type d -name "x64" | head -n 1)"
  DXVK_X32_SRC="$(dirname "$DXVK_X64_SRC")/x32"
fi

# 3. Build AppIcon.icns from assets/icon.png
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

# 4. Assemble .app bundle
APP_OUT="$DIST_DIR/$APP_NAME.app"
echo "==> Ensamblando $APP_OUT..."
rm -rf "$APP_OUT"
mkdir -p "$APP_OUT/Contents/MacOS" "$APP_OUT/Contents/Resources/dxvk/x64" "$APP_OUT/Contents/Resources/dxvk/x32"

cp -Rc "$WINE_SRC" "$APP_OUT/Contents/Resources/wine"
rm -rf "$APP_OUT/Contents/Resources/wine/share/wine/gecko" "$APP_OUT/Contents/Resources/wine/share/wine/mono"

cp -f "$DXVK_X64_SRC/"*.dll "$APP_OUT/Contents/Resources/dxvk/x64/"
cp -f "$DXVK_X32_SRC/"*.dll "$APP_OUT/Contents/Resources/dxvk/x32/"

if [ "$UNIFIED" -eq 1 ]; then
  echo "==> Deduplicando archivos compartidos entre Español y English ($EDITION_LABEL)..."
  python3 - "$ES_SRC" "$EN_SRC" "$APP_OUT/Contents/Resources" << 'PYEOF'
import hashlib
import os
import shutil
import subprocess
import sys

es_root, en_root, res_root = sys.argv[1], sys.argv[2], sys.argv[3]
shared_root = os.path.join(res_root, "game_shared")
es_out = os.path.join(res_root, "langs", "es")
en_out = os.path.join(res_root, "langs", "en")

SKIP_NAMES = {".DS_Store", "PvZ_Hook.log"}

def collect_files(base):
    result = {}
    for dirpath, dirnames, filenames in os.walk(base):
        dirnames[:] = [d for d in dirnames if d != "__MACOSX"]
        for fn in filenames:
            if fn in SKIP_NAMES:
                continue
            full = os.path.join(dirpath, fn)
            rel = os.path.relpath(full, base)
            result[rel] = full
    return result

def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        while True:
            chunk = f.read(1024 * 1024)
            if not chunk:
                break
            h.update(chunk)
    return h.hexdigest()

def copy_fast(src, dst):
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    # Try APFS clonefile first for speed, fallback to copy2
    r = subprocess.run(["cp", "-c", src, dst], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    if r.returncode != 0:
        shutil.copy2(src, dst)

es_files = collect_files(es_root)
en_files = collect_files(en_root)
all_rels = sorted(set(es_files) | set(en_files))

stats = {"shared": [0, 0], "es": [0, 0], "en": [0, 0]}

for rel in all_rels:
    in_es = rel in es_files
    in_en = rel in en_files
    if in_es and in_en:
        p_es, p_en = es_files[rel], en_files[rel]
        sz_es, sz_en = os.path.getsize(p_es), os.path.getsize(p_en)
        if sz_es == sz_en and sha256_file(p_es) == sha256_file(p_en):
            copy_fast(p_es, os.path.join(shared_root, rel))
            stats["shared"][0] += 1
            stats["shared"][1] += sz_es
        else:
            copy_fast(p_es, os.path.join(es_out, rel))
            copy_fast(p_en, os.path.join(en_out, rel))
            stats["es"][0] += 1
            stats["es"][1] += sz_es
            stats["en"][0] += 1
            stats["en"][1] += sz_en
    elif in_es:
        p_es = es_files[rel]
        copy_fast(p_es, os.path.join(es_out, rel))
        stats["es"][0] += 1
        stats["es"][1] += os.path.getsize(p_es)
    else:
        p_en = en_files[rel]
        copy_fast(p_en, os.path.join(en_out, rel))
        stats["en"][0] += 1
        stats["en"][1] += os.path.getsize(p_en)

def mb(b): return f"{b / (1024*1024):.1f} MB"
print(f"    Compartidos (game_shared): {stats['shared'][0]} archivos ({mb(stats['shared'][1])})")
print(f"    Español (langs/es):        {stats['es'][0]} archivos ({mb(stats['es'][1])})")
print(f"    English (langs/en):        {stats['en'][0]} archivos ({mb(stats['en'][1])})")
PYEOF

  chmod -R u+w "$APP_OUT/Contents/Resources/game_shared" "$APP_OUT/Contents/Resources/langs"
  if [ -f "$APP_OUT/Contents/Resources/langs/es/version.dll" ] && [ -f "$REPO_ROOT/scripts/patch-version-dll.py" ]; then
    echo "==> Aplicando parche de estabilidad a langs/es/version.dll (fix crash al volver al menú)..."
    python3 "$REPO_ROOT/scripts/patch-version-dll.py" "$APP_OUT/Contents/Resources/langs/es/version.dll"
  fi
else
  cp -Rc "$ES_SRC" "$APP_OUT/Contents/Resources/game"
  chmod -R u+w "$APP_OUT/Contents/Resources/game"
  if [ -f "$APP_OUT/Contents/Resources/game/version.dll" ] && [ -f "$REPO_ROOT/scripts/patch-version-dll.py" ]; then
    echo "==> Aplicando parche de estabilidad a version.dll (fix crash al volver al menú)..."
    python3 "$REPO_ROOT/scripts/patch-version-dll.py" "$APP_OUT/Contents/Resources/game/version.dll"
  fi
  rm -f "$APP_OUT/Contents/Resources/game/PvZ_Hook.log"
fi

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
    <string>$BUILD_NUM</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.strategy-games</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSHumanReadableCopyright</key>
    <string>Plants vs. Zombies Fusion 4.2 ($APP_NAME) — macOS Apple Silicon Wrapper (Alpha 0.3)</string>
    <key>NSSupportsAutomaticGraphicsSwitching</key>
    <false/>
    <key>PVZEnglishEdition</key>
    <string>$EDITION_LABEL</string>
</dict>
</plist>
PLIST

# 5. Compile native Apple Silicon (arm64) Swift launcher
echo "==> Compilando lanzador nativo Apple Silicon (arm64)..."
swiftc -O -target arm64-apple-macos13.0 \
  "$REPO_ROOT/src/PVZFusionLauncher.swift" \
  -o "$APP_OUT/Contents/MacOS/PVZFusion"
chmod +x "$APP_OUT/Contents/MacOS/PVZFusion"
codesign --force --sign - "$APP_OUT/Contents/MacOS/PVZFusion"
xattr -cr "$APP_OUT"

echo "==> ¡Listo! App creada en: $APP_OUT ($(du -sh "$APP_OUT" | awk '{print $1}'))"

# 6. Optional DMG creation
if [ "$MAKE_DMG" = "--dmg" ]; then
  DMG_OUT="$DIST_DIR/$DMG_NAME"
  STAGE="$BUILD_DIR/dmg_stage_${EDITION_LOWER}"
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
