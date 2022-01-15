#!/bin/sh
# exit when any command fails
set -e

ACTION="Validate Play Store JSON key"

echo "$ACTION: Start"

bundle exec fastlane android validate_key

echo "$ACTION: Done"