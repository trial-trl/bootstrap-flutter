#!/bin/sh
# The version of a build of the app, from git, never from pubspec.yaml (its 0.0.0+1 stays):
#   name   X.Y.Z of the newest tag `vX.Y.Z` reachable from the commit (semantic-release, README);
#          0.0.0 with no tag
#   number how many commits lead to the commit: grows with every commit of main, as the stores
#          and the MSIX want
#   msix   X.Y.Z.0, the four parts of the MSIX version (the last one stays 0, as the Store asks)
#
# Usage: sh scripts/release/version.sh [flags|name|number|msix]
#   flags (default): `--build-name=X.Y.Z --build-number=N`, for `flutter build`
set -eu

cd "$(dirname "$0")/../.."

tag=$(git describe --tags --match 'v[0-9]*' --abbrev=0 2> /dev/null || true)
name=${tag#v}
# a prerelease or build suffix (v1.2.0-rc.1) has no place in the four numbers of Windows
name=${name%%[-+]*}
name=${name:-0.0.0}
# 0 out of a git repository (a copy of the folder, a zip)
number=$(git rev-list --count HEAD 2> /dev/null || echo 0)

case "${1:-flags}" in
    flags) echo "--build-name=$name --build-number=$number" ;;
    name) echo "$name" ;;
    number) echo "$number" ;;
    msix) echo "$name.0" ;;
    *)
        echo "Usage: sh scripts/release/version.sh [flags|name|number|msix]" >&2
        exit 1
        ;;
esac
