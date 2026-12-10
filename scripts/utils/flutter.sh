#!/bin/sh
# Runs flutter or dart with the version of .fvmrc: through FVM when it is
# installed, else the one on the PATH (CI with subosito/flutter-action).
#   sh scripts/utils/flutter.sh analyze
#   sh scripts/utils/flutter.sh dart format lib
set -e

if [ "$1" = "dart" ]; then
    tool=dart
    shift
else
    tool=flutter
fi

if command -v fvm > /dev/null 2>&1; then
    exec fvm "$tool" "$@"
fi

exec "$tool" "$@"
