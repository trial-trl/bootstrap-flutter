#!/bin/sh
# Packs the Linux bundle of the last build (scripts/build/app.sh linux) into
# build/linux-artifacts: the .tar.gz always (a folder that runs where it is
# extracted); in release also the .deb (dpkg-deb), which brings the system
# libraries by apt, and, on x64, the AppImage, which carries them inside.
#   sh scripts/linux/package.sh [release|profile|debug]
set -e

cd "$(dirname "$0")/../.."
. scripts/project.sh

mode="${1:-release}"

case "$(uname -m)" in
    x86_64) arch="x64" ;;
    aarch64 | arm64) arch="arm64" ;;
    *) arch="$(uname -m)" ;;
esac

name=$(sh scripts/release/version.sh name)
number=$(sh scripts/release/version.sh number)
bundle="build/linux/$arch/$mode/bundle"
out="build/linux-artifacts"

if [ ! -x "$bundle/$APP_SLUG" ]; then
    echo "No $bundle/$APP_SLUG: build it first (yarn build linux)" >&2
    exit 1
fi

# the version.json of the assets comes from the pubspec.yaml even with
# --build-name: it gets the version of the build (package_info_plus reads it)
version_json="$bundle/data/flutter_assets/version.json"
if [ -f "$version_json" ]; then
    sed -i -e "s/\"version\":\"[^\"]*\"/\"version\":\"$name\"/" \
        -e "s/\"build_number\":\"[^\"]*\"/\"build_number\":\"$number\"/" "$version_json"
fi

# the menu entry of the packages, from linux/packaging/app.desktop
desktop="build/linux-artifacts/$APP_ID.desktop"
mkdir -p "$out"
sed -e "s|@APP_TITLE@|$APP_TITLE|g" -e "s|@APP_DESCRIPTION@|$APP_DESCRIPTION|g" \
    -e "s|@APP_SLUG@|$APP_SLUG|g" -e "s|@APP_ID@|$APP_ID|g" \
    linux/packaging/app.desktop > "$desktop"

folder="$APP_SLUG-$name+$number"
tarball="$out/$folder-linux-$arch-$mode.tar.gz"
tar -czf "$tarball" -C "$(dirname "$bundle")" --transform "s|^bundle|$folder|" bundle
echo "$tarball"

[ "$mode" = "release" ] || exit 0

if command -v dpkg-deb > /dev/null 2>&1; then
    sh scripts/linux/deb.sh "$bundle" "$name" "$number" "$arch" "$out" "$desktop"
else
    echo "No dpkg-deb: no .deb" >&2
fi

if [ "$arch" = "x64" ]; then
    sh scripts/linux/appimage.sh "$bundle" "$name" "$number" "$out" "$desktop"
fi
