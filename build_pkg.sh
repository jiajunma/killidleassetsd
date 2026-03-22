#!/bin/sh
# Build macOS installer .pkg for killidleassetsd
# Usage: ./build_pkg.sh
# Output: dist/killidleassetsd.pkg

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="${SCRIPT_DIR}/build"
DIST_DIR="${SCRIPT_DIR}/dist"
PKG_ID="com.github.hoxide.killidleassetsd"
PKG_VERSION="1.0.0"

echo "Cleaning build directory..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR/payload/usr/local/bin"
mkdir -p "$BUILD_DIR/scripts"
mkdir -p "$DIST_DIR"

echo "Staging payload..."
cp "${SCRIPT_DIR}/src/killidleassetsd" "$BUILD_DIR/payload/usr/local/bin/killidleassetsd"
chmod 755 "$BUILD_DIR/payload/usr/local/bin/killidleassetsd"

echo "Staging installer scripts..."
cp "${SCRIPT_DIR}/scripts/preinstall" "$BUILD_DIR/scripts/preinstall"
cp "${SCRIPT_DIR}/scripts/postinstall" "$BUILD_DIR/scripts/postinstall"
chmod 755 "$BUILD_DIR/scripts/preinstall"
chmod 755 "$BUILD_DIR/scripts/postinstall"

echo "Building package..."
pkgbuild \
    --root "$BUILD_DIR/payload" \
    --scripts "$BUILD_DIR/scripts" \
    --identifier "$PKG_ID" \
    --version "$PKG_VERSION" \
    --ownership recommended \
    "${DIST_DIR}/killidleassetsd.pkg"

echo "Cleaning up..."
rm -rf "$BUILD_DIR"

echo ""
echo "Package built: ${DIST_DIR}/killidleassetsd.pkg"
echo ""
echo "Install via GUI:  double-click the .pkg file"
echo "Install via CLI:  sudo installer -pkg ${DIST_DIR}/killidleassetsd.pkg -target /"
