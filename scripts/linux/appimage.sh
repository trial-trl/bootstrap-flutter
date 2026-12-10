#!/bin/sh
# Packs a Linux bundle as an AppImage: one file that runs on any recent
# distribution without installing anything, with GTK 3 and the rest the app
# links to inside it (linuxdeploy and its GTK plugin). What every desktop
# has stays out (glibc, OpenGL/EGL, X11, fonts). The tools come pinned by
# version and SHA-256 into build/linux-tools. Only x64.
#   sh scripts/linux/appimage.sh <bundle> <X.Y.Z> <build> <out dir> <desktop file>
set -e

. scripts/project.sh

bundle="$1"
name="$2"
number="$3"
out="$4"
desktop="$5"

tools="$(pwd)/build/linux-tools"
mkdir -p "$tools"

# fetch: <file> <url> <sha256>
fetch() {
    if ! echo "$3  $tools/$1" | sha256sum -c --status 2> /dev/null; then
        curl -fsSL -o "$tools/$1" "$2"
        echo "$3  $tools/$1" | sha256sum -c --quiet
    fi
    chmod +x "$tools/$1"
}
fetch linuxdeploy-x86_64.AppImage \
    https://github.com/linuxdeploy/linuxdeploy/releases/download/1-alpha-20251107-1/linuxdeploy-x86_64.AppImage \
    c20cd71e3a4e3b80c3483cef793cda3f4e990aca14014d23c544ca3ce1270b4d
fetch linuxdeploy-plugin-gtk.sh \
    https://raw.githubusercontent.com/linuxdeploy/linuxdeploy-plugin-gtk/7a3fbc31a9e5075073ff8790f26effbac5f84453/linuxdeploy-plugin-gtk.sh \
    b0f4cbc684a0103a9651f0955b635eaea0096b3a66c0f5a2c2aa337960375171
fetch appimagetool-x86_64.AppImage \
    https://github.com/AppImage/appimagetool/releases/download/1.9.1/appimagetool-x86_64.AppImage \
    ed4ce84f0d9caff66f50bcca6ff6f35aae54ce8135408b3fa33abfc3cb384eb0

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
appdir="$work/AppDir"
root=$(pwd)

# the bundle as it is in usr/bin: the engine finds data/ and lib/ beside
# the executable
mkdir -p "$appdir/usr/bin"
cp -a "$bundle/." "$appdir/usr/bin/"

# the tools are AppImages, extracted on each run (a container has no FUSE)
(
    cd "$tools"
    LD_LIBRARY_PATH="$appdir/usr/bin/lib" APPIMAGE_EXTRACT_AND_RUN=1 DEPLOY_GTK_VERSION=3 \
        PATH="$tools:$PATH" ./linuxdeploy-x86_64.AppImage --appdir "$appdir" \
        --executable "$appdir/usr/bin/$APP_SLUG" \
        --deploy-deps-only "$appdir/usr/bin/lib" \
        --desktop-file "$root/$desktop" \
        --icon-file "$root/assets/brand/icon.png" --icon-filename "$APP_ID" \
        --plugin gtk > "$work/linuxdeploy.log" 2>&1
) || {
    tail -20 "$work/linuxdeploy.log" >&2
    exit 1
}

package="$root/$out/$APP_SLUG-$name+$number-x86_64.AppImage"
(
    cd "$tools"
    ARCH=x86_64 APPIMAGE_EXTRACT_AND_RUN=1 ./appimagetool-x86_64.AppImage --no-appstream \
        "$appdir" "$package" > "$work/appimagetool.log" 2>&1
) || {
    tail -20 "$work/appimagetool.log" >&2
    exit 1
}
echo "$out/$(basename "$package")"
