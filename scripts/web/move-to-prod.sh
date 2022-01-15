#!/bin/sh
# exit when any command fails
set -e

ACTION="Move web build to production"

echo "$ACTION: Start"

rsync -a build/web/ "$APP_ROOT"

rm -rf build/web

echo "Moved to $APP_ROOT"

echo "$ACTION: Done"