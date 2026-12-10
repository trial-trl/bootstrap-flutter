#!/bin/sh
# Builds the app for a target with the variables of an env variant and the
# version of the tag (scripts/release/version.sh), never the 0.0.0+1 of the
# pubspec.yaml:
#   yarn build <target> [variant] [flutter build args]
#   yarn build apk prod
#   yarn build web dev --debug
#   yarn build linux prod     -> also the .tar.gz, the .deb and the AppImage
#   yarn build windows prod   -> also the MSIX (msix_config of pubspec.yaml)
# Targets: apk, appbundle, ipa, ios, web, linux, windows, macos.
set -e

cd "$(dirname "$0")/../.."

target="$1"
shift || true

case "$target" in
    apk | appbundle | ipa | ios | web | linux | windows | macos) ;;
    *)
        echo "Usage: yarn build <apk|appbundle|ipa|ios|web|linux|windows|macos> [variant] [flutter build args]" >&2
        exit 1
        ;;
esac

variant=""
case "$1" in
    "" | -*) ;;
    *) variant="$1"; shift ;;
esac

env_file=$(sh scripts/dev/env.sh "$variant")
flutter="sh scripts/utils/flutter.sh"

mode="release"
for arg in "$@"; do
    case "$arg" in
        --debug) mode="debug" ;;
        --profile) mode="profile" ;;
    esac
done

# the stack of the obfuscated release goes to build/debug-info, for Sentry
# or `flutter symbolize`
extra=""
case "$target" in
    apk | appbundle | ipa | ios | macos)
        [ "$mode" = "release" ] && extra="--obfuscate --split-debug-info=build/debug-info/$target"
        ;;
esac

echo "Building $target ($mode) with $env_file, version $(sh scripts/release/version.sh name)+$(sh scripts/release/version.sh number)"

# shellcheck disable=SC2046,SC2086
$flutter build "$target" --dart-define-from-file="$env_file" $(sh scripts/release/version.sh) $extra "$@"

case "$target" in
    linux) sh scripts/linux/package.sh "$mode" ;;
    windows)
        if [ "$mode" = "release" ]; then
            # signed with the certificate of msix_config (certificate_path and
            # certificate_password), else with a test one, not installed here
            $flutter dart run msix:create --build-windows false --install-certificate false \
                --version "$(sh scripts/release/version.sh msix)"
        fi
        ;;
esac
