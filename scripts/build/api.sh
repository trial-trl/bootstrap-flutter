#!/bin/sh
# The client of the API, from api/spec/api.(json|yaml): generated into
# api/generated/<name> (out of git), with its own pub get and build_runner.
#   sh scripts/build/api.sh [--name=api_client] [--api=api] [--force]
set -e

cd "$(dirname "$0")/../.."

node scripts/node/generate/api.js "$@"

name=api_client
for arg in "$@"; do
    case "$arg" in
        --name=*) name="${arg#--name=}" ;;
    esac
done

package="api/generated/$name"

if [ -f "$package/pubspec.yaml" ]; then
    flutter="sh $PWD/scripts/utils/flutter.sh"
    (cd "$package" && $flutter pub get && $flutter dart run build_runner build)
fi
