#!/bin/sh
# The env file of a variant, for `--dart-define-from-file` (Flutter reads the
# .env format itself): `.env.<variant>` when it exists, else `.env`, else
# `.env.example`. Each line becomes a `String.fromEnvironment` (lib/shared/env.dart).
#   sh scripts/dev/env.sh [variant]   -> prints the path of the file
set -e

variant="$1"

if [ -n "$variant" ] && [ -f ".env.$variant" ]; then
    echo ".env.$variant"
elif [ -n "$variant" ] && [ "$variant" != "default" ]; then
    echo "No .env.$variant: create it from .env.example" >&2
    exit 1
elif [ -f ".env" ]; then
    echo ".env"
else
    echo ".env.example"
fi
