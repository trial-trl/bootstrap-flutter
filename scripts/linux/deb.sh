#!/bin/sh
# Packs a Linux bundle as a .deb for Debian and Ubuntu: the bundle in
# /opt/<slug>, the command in /usr/bin, the menu entry and the icon. The
# system libraries come as dependencies; add the ones your plugins link to.
#   sh scripts/linux/deb.sh <bundle> <X.Y.Z> <build> <x64|arm64> <out dir> <desktop file>
set -e

. scripts/project.sh

bundle="$1"
name="$2"
number="$3"
arch="$4"
out="$5"
desktop="$6"

case "$arch" in
    x64) deb_arch="amd64" ;;
    arm64) deb_arch="arm64" ;;
    *) echo "No .deb for $arch" >&2 && exit 1 ;;
esac

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
root="$work/$APP_SLUG"

mkdir -p "$root/DEBIAN" "$root/opt/$APP_SLUG" "$root/usr/bin" "$root/usr/share/applications" \
    "$root/usr/share/icons/hicolor/512x512/apps"
cp -a "$bundle/." "$root/opt/$APP_SLUG/"
ln -s "/opt/$APP_SLUG/$APP_SLUG" "$root/usr/bin/$APP_SLUG"
cp "$desktop" "$root/usr/share/applications/$APP_ID.desktop"
cp assets/brand/icon.png "$root/usr/share/icons/hicolor/512x512/apps/$APP_ID.png"
chmod -R u+rwX,go+rX,go-w "$root"

size=$(du -sk "$root/opt" "$root/usr" | awk '{ total += $1 } END { print total }')
# libegl1 and libgles2: the engine opens them to draw (dlopen, out of ldd);
# the t64 names are the ones of Ubuntu 24.04
cat > "$root/DEBIAN/control" << CONTROL
Package: $APP_SLUG
Version: $name+$number
Architecture: $deb_arch
Maintainer: $APP_MAINTAINER
Installed-Size: $size
Depends: libgtk-3-0 | libgtk-3-0t64, libegl1, libgles2
Section: misc
Priority: optional
Homepage: $APP_HOMEPAGE
Description: $APP_TITLE
 $APP_DESCRIPTION
CONTROL

package="$out/${APP_SLUG}_$name+${number}_$deb_arch.deb"
dpkg-deb --root-owner-group -Zxz --build "$root" "$package" > /dev/null
echo "$package"
