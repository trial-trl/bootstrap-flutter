#!/bin/sh
# Regenerates everything out of git: the packages, the client of the API
# (when api/spec/api.json or .yaml exists) and the build_runner output of
# the app.
# Run it after a checkout, a rebase or a change to an entity, mapper or
# translation.
#   sh scripts/build/generate.sh
set -e

cd "$(dirname "$0")/../.."

flutter="sh $PWD/scripts/utils/flutter.sh"

if [ -f api/spec/api.json ] || [ -f api/spec/api.yaml ] || [ -f api/spec/api.yml ]; then
    sh scripts/build/api.sh
fi

for package in packages/*/; do
    [ -f "$package/pubspec.yaml" ] || continue
    if grep -q "build_runner" "$package/pubspec.yaml"; then
        (cd "$package" && $flutter pub get && $flutter dart run build_runner build --delete-conflicting-outputs)
    fi
done

$flutter pub get

if grep -q "build_runner" pubspec.yaml; then
    $flutter dart run build_runner build --delete-conflicting-outputs
fi
