#!/bin/bash
# Builds better-mpc-hc_<version>_amd64.deb for Ubuntu/Debian from the AppDir of the AppImage
# (linux/build/AppDir after build-appimage.sh, or the squashfs-root of "<AppImage> --appimage-extract").
# The package installs the player and its Wine in /opt/better-mpc-hc, the launcher as
# /usr/bin/better-mpc-hc, the menu entry and the icons. It doesn't change the default applications.
#
# Usage: linux/build-deb.sh <AppDir or squashfs-root> [output folder]
# Needs: dpkg-deb, strings (binutils) and python3 with PIL (or ImageMagick).
# Environment:
#   VERSION         version of the package, the default is the product version of the exe
#   DEB_COMPRESS    xz (default) or zstd
#   DEB_FULL_WINE   1 keeps the parts of Wine the 64-bit player doesn't use: the 32-bit Windows
#                   libraries (wine/lib/wine/i386-windows) and the import libraries (*.a)
set -euo pipefail

if [ $# -lt 1 ]; then
    echo "Usage: $0 <AppDir or squashfs-root> [output folder]" >&2
    exit 1
fi

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
REPO_DIR=$(dirname "$SCRIPT_DIR")
APPDIR=$(readlink -f "$1")
OUT_DIR=$(mkdir -p "${2:-$REPO_DIR/bin}" && readlink -f "${2:-$REPO_DIR/bin}")
PACKAGE=better-mpc-hc
APP_EXE="$APPDIR/opt/better-mpc-hc/Better-MPC-HC64.exe"

for file in "$APP_EXE" "$APPDIR/wine/bin/wine" "$APPDIR/defaults.reg" "$APPDIR/better-mpc-hc.png"; do
    if [ ! -f "$file" ]; then
        echo "Not an AppDir of Better MPC-HC, missing: $file" >&2
        exit 1
    fi
done
for file in better-mpc-hc better-mpc-hc.desktop copyright deb-postinst deb-postrm; do
    if [ ! -f "$SCRIPT_DIR/$file" ]; then
        echo "Missing: $SCRIPT_DIR/$file" >&2
        exit 1
    fi
done

# "2.2.4 (926b8a8cf) (branch)" in the version resource of the exe -> 2.2.4
if [ -z "${VERSION:-}" ]; then
    VERSION=$(strings -el "$APP_EXE" | grep -A1 -x 'ProductVersion' | sed -n '2s/^\([0-9][0-9.]*[0-9]\).*/\1/p')
fi
if ! [[ "$VERSION" =~ ^[0-9][0-9a-zA-Z.+~]*$ ]]; then
    echo "Cannot use the version '$VERSION', set VERSION" >&2
    exit 1
fi

WORK_DIR=$(mktemp -d "${TMPDIR:-/tmp}/$PACKAGE-deb.XXXXXX")
trap 'rm -rf "$WORK_DIR"' EXIT
PKG="$WORK_DIR/pkg"
OPT="$PKG/opt/$PACKAGE"

echo "Copying Better MPC-HC $VERSION and Wine..."
mkdir -p "$PKG/DEBIAN" "$PKG/opt" "$PKG/usr/bin" "$PKG/usr/share/applications" "$PKG/usr/share/doc/$PACKAGE"
cp -a "$APPDIR/opt/better-mpc-hc" "$OPT"
cp -a "$APPDIR/wine" "$OPT/wine"
cp "$APPDIR/defaults.reg" "$OPT/defaults.reg"

# the C headers are only needed to compile programs with Wine
rm -rf "$OPT/wine/include"
if [ "${DEB_FULL_WINE:-0}" != 1 ]; then
    rm -rf "$OPT/wine/lib/wine/i386-windows"
    find "$OPT/wine/lib/wine" -name '*.a' -delete
fi

install -m 755 "$SCRIPT_DIR/better-mpc-hc" "$PKG/usr/bin/better-mpc-hc"
install -m 644 "$SCRIPT_DIR/better-mpc-hc.desktop" "$PKG/usr/share/applications/better-mpc-hc.desktop"
install -m 644 "$SCRIPT_DIR/copyright" "$PKG/usr/share/doc/$PACKAGE/copyright"

echo "Creating the icons..."
ICON="$APPDIR/better-mpc-hc.png"
for size in 16 24 32 48 64 128 256; do
    mkdir -p "$PKG/usr/share/icons/hicolor/${size}x$size/apps"
done
if python3 -c 'import PIL' 2>/dev/null; then
    python3 - "$ICON" "$PKG/usr/share/icons/hicolor" <<'EOF'
import sys
from PIL import Image

icon = Image.open(sys.argv[1]).convert("RGBA")
for size in (16, 24, 32, 48, 64, 128, 256):
    icon.resize((size, size), Image.LANCZOS).save(
        "%s/%dx%d/apps/better-mpc-hc.png" % (sys.argv[2], size, size), optimize=True)
EOF
else
    for size in 16 24 32 48 64 128 256; do
        convert "$ICON" -resize "${size}x$size" "$PKG/usr/share/icons/hicolor/${size}x$size/apps/better-mpc-hc.png"
    done
fi

# the files of the AppDir can have any mode (0700 folders after unsquashfs), the package needs them
# readable by everybody and writable only by root; dpkg-deb --root-owner-group sets the owner
chmod -R u+rwX,go+rX,go-w "$PKG"
find "$PKG" -type f -perm /6000 -exec chmod ug-s {} +

cat > "$PKG/DEBIAN/control" <<EOF
Package: $PACKAGE
Version: $VERSION
Architecture: amd64
Maintainer: ${DEB_MAINTAINER:-Better MPC-HC <PPtechk@users.noreply.github.com>}
Installed-Size: $(du -sk --exclude=DEBIAN "$PKG" | cut -f 1)
Depends: libc6 (>= 2.25), libgcc-s1, libx11-6, libxext6, libxrender1, libxrandr2, libxi6, libxcursor1, libxcomposite1, libxfixes3, libxinerama1, libfreetype6, libfontconfig1, libgl1, libpulse0
Recommends: libasound2t64 | libasound2, libgnutls30t64 | libgnutls30, libdbus-1-3, libudev1, libvulkan1, libegl1, libxxf86vm1, fonts-dejavu-core | fonts-liberation, libnotify-bin, desktop-file-utils
Section: video
Priority: optional
Homepage: https://github.com/PPtechk/Better-MPC-HC
Description: Media player with a Skip Intro/Outro button and volume up to 200%
 Better MPC-HC is a fork of Media Player Classic - Home Cinema with a
 Skip Intro/Outro button, volume up to 200% and LAV Filters 0.83 (AV1).
 .
 It is a Windows program: this package contains its Windows build and the
 Wine that runs it in /opt/better-mpc-hc, Wine doesn't have to be installed.
 The settings of each user are in ~/.local/share/better-mpc-hc,
 "better-mpc-hc --reset" deletes them.
EOF
install -m 755 "$SCRIPT_DIR/deb-postinst" "$PKG/DEBIAN/postinst"
install -m 755 "$SCRIPT_DIR/deb-postrm" "$PKG/DEBIAN/postrm"
(cd "$PKG" && find opt usr -type f -print0 | LC_ALL=C sort -z | xargs -0 md5sum) > "$PKG/DEBIAN/md5sums"
chmod 644 "$PKG/DEBIAN/control" "$PKG/DEBIAN/md5sums"

OUTPUT="$OUT_DIR/${PACKAGE}_${VERSION}_amd64.deb"
echo "Creating the package..."
dpkg-deb --root-owner-group "-Z${DEB_COMPRESS:-xz}" --build "$PKG" "$OUTPUT"
echo "Done: $OUTPUT"
