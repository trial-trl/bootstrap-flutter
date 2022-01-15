#!/bin/sh
# exit when any command fails
set -e

ACTION="Build web production"

echo "$ACTION: Start"

sh ./scripts/generate-api.sh

flutter build web

echo "$ACTION: Done"