#!/bin/sh
# exit when any command fails
set -e

ACTION="Build Android staging"

echo "$ACTION: Start"

sh ./scripts/generate-api.sh

bundle exec fastlane android dev

echo "$ACTION: Done"