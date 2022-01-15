#!/bin/sh
# exit when any command fails
set -e

ACTION="Generate API from OpenAPI"

echo "$ACTION: Start"

FILE="$PWD/api.yaml"
if [ -f "$FILE" ]; then
    yarn api:generate --test=no
fi

echo "$ACTION: Done"