#!/bin/sh
# exit when any command fails
set -e

ACTION="Deploy beta version with Fastlane"

echo "$ACTION: Start"

bundle exec fastlane ios beta

echo "$ACTION: Done"