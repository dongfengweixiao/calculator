#!/usr/bin/env bash
set -euo pipefail

# Packages a Flutter Linux release bundle into:
#   1) .tar.gz archive
#   2) .AppImage
#   3) .flatpak single-file bundle
#
# Usage:
#   packaging/linux/scripts/package_linux.sh <arch: x64|aarch64> <bundle_dir> <out_dir> [version]

ARCH="${1:?Usage: $0 <x64|aarch64> <bundle_dir> <out_dir> [version]}"
BUNDLE_DIR="$(realpath "${2:?Missing bundle_dir}")"
OUT_DIR="$(mkdir -p "${3:?Missing out_dir}" && realpath "$3")"
VERSION="${4:-0.0.0}"

APP_ID="io.github.dongfengweixiao.calculator"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd)"
PKG_DIR="$REPO_ROOT/packaging/linux"
WORK_DIR="$(mktemp -d)"
trap 'rm -rf "$WORK_DIR"' EXIT

case "$ARCH" in
  x64)
    APPIMAGE_ARCH="x86_64"
    FLATPAK_ARCH="x86_64"
    ;;
  aarch64)
    APPIMAGE_ARCH="aarch64"
    FLATPAK_ARCH="aarch64"
    ;;
  *)
    echo "Unsupported architecture: $ARCH (expected x64 or aarch64)" >&2
    exit 1
    ;;
esac

if [[ ! -x "$BUNDLE_DIR/calculator" ]]; then
  echo "Expected executable at $BUNDLE_DIR/calculator" >&2
  exit 1
fi

echo "==> [1/3] Building tar.gz archive for linux-${ARCH}..."
TAR_STAGE="$WORK_DIR/calculator-${VERSION}-linux-${ARCH}"
mkdir -p "$TAR_STAGE"
cp -a "$BUNDLE_DIR/." "$TAR_STAGE/"
cp "$PKG_DIR/${APP_ID}.desktop" "$TAR_STAGE/"
cp "$REPO_ROOT/assets/logo.png" "$TAR_STAGE/${APP_ID}.png"
tar -C "$WORK_DIR" -czf "$OUT_DIR/calculator-${VERSION}-linux-${ARCH}.tar.gz" "calculator-${VERSION}-linux-${ARCH}"

echo "==> [2/3] Building AppImage for linux-${ARCH}..."
APPDIR="$WORK_DIR/AppDir"
mkdir -p \
  "$APPDIR/usr/bin" \
  "$APPDIR/usr/share/applications" \
  "$APPDIR/usr/share/metainfo" \
  "$APPDIR/usr/share/icons/hicolor/scalable/apps" \
  "$APPDIR/usr/share/icons/hicolor/512x512/apps"

cp -a "$BUNDLE_DIR/." "$APPDIR/usr/bin/"
chmod +x "$APPDIR/usr/bin/calculator"

cat <<'EOF' > "$APPDIR/AppRun"
#!/bin/sh
HERE="$(dirname "$(readlink -f "$0")")"
export LD_LIBRARY_PATH="$HERE/usr/bin/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
exec "$HERE/usr/bin/calculator" "$@"
EOF
chmod +x "$APPDIR/AppRun"

cp "$PKG_DIR/${APP_ID}.desktop" "$APPDIR/${APP_ID}.desktop"
cp "$PKG_DIR/${APP_ID}.desktop" "$APPDIR/usr/share/applications/${APP_ID}.desktop"
cp "$PKG_DIR/${APP_ID}.metainfo.xml" "$APPDIR/usr/share/metainfo/${APP_ID}.metainfo.xml"
cp "$REPO_ROOT/assets/logo.png" "$APPDIR/${APP_ID}.png"
cp "$REPO_ROOT/assets/logo.png" "$APPDIR/usr/share/icons/hicolor/512x512/apps/${APP_ID}.png"
cp "$REPO_ROOT/assets/logo.svg" "$APPDIR/usr/share/icons/hicolor/scalable/apps/${APP_ID}.svg"
ln -sf "${APP_ID}.png" "$APPDIR/.DirIcon"

APPIMAGETOOL="$WORK_DIR/appimagetool-${APPIMAGE_ARCH}.AppImage"
curl -fSL \
  "https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-${APPIMAGE_ARCH}.AppImage" \
  -o "$APPIMAGETOOL"
chmod +x "$APPIMAGETOOL"

ARCH="$APPIMAGE_ARCH" "$APPIMAGETOOL" --appimage-extract-and-run \
  "$APPDIR" \
  "$OUT_DIR/calculator-${VERSION}-linux-${ARCH}.AppImage"

echo "==> [3/3] Building Flatpak bundle for linux-${ARCH}..."
FLATPAK_STAGE="$WORK_DIR/flatpak_stage"
mkdir -p "$FLATPAK_STAGE/bundle"
cp -a "$BUNDLE_DIR/." "$FLATPAK_STAGE/bundle/"
cp "$PKG_DIR/flatpak/${APP_ID}.yml" "$FLATPAK_STAGE/${APP_ID}.yml"
cp "$PKG_DIR/${APP_ID}.desktop" "$FLATPAK_STAGE/"
cp "$PKG_DIR/${APP_ID}.metainfo.xml" "$FLATPAK_STAGE/"
cp "$REPO_ROOT/assets/logo.svg" "$FLATPAK_STAGE/"
cp "$REPO_ROOT/assets/logo.png" "$FLATPAK_STAGE/"

flatpak-builder \
  --force-clean \
  --user \
  --disable-rofiles-fuse \
  --arch="$FLATPAK_ARCH" \
  --repo="$WORK_DIR/flatpak-repo" \
  "$WORK_DIR/flatpak-build" \
  "$FLATPAK_STAGE/${APP_ID}.yml"

flatpak build-bundle \
  --arch="$FLATPAK_ARCH" \
  "$WORK_DIR/flatpak-repo" \
  "$OUT_DIR/calculator-${VERSION}-linux-${ARCH}.flatpak" \
  "$APP_ID" \
  --runtime-repo=https://flathub.org/repo/flathub.flatpakrepo

echo "==> Packaged Linux artifacts:"
ls -lh "$OUT_DIR"
