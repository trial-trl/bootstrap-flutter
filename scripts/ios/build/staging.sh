#!/bin/sh
# exit when any command fails
set -e

ACTION="Build iOS staging"

echo "$ACTION: Start"

sh ./scripts/generate-api.sh

bundle exec fastlane ios apk

echo "$ACTION: Done"