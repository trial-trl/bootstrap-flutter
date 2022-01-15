#!/bin/sh
# exit when any command fails
set -e

ACTION="Build iOS release"

echo "$ACTION: Start"

sh ./scripts/generate-api.sh

bundle exec fastlane ios build

echo "$ACTION: Done"