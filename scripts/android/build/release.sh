#!/bin/sh
# exit when any command fails
set -e

ACTION="Build Android release"

echo "$ACTION: Start"

sh ./scripts/generate-api.sh

bundle exec fastlane android build

echo "$ACTION: Done"