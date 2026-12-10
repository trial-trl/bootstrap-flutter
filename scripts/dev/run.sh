#!/bin/sh
# `flutter run` with the variables of an env variant:
#   yarn start [variant] [flutter run args]
#   yarn start -d linux
#   yarn start prod -d chrome
set -e

variant=""
case "$1" in
    ""|-*) ;;
    *) variant="$1"; shift ;;
esac

env_file=$(sh scripts/dev/env.sh "$variant")

exec sh scripts/utils/flutter.sh run --dart-define-from-file="$env_file" "$@"
