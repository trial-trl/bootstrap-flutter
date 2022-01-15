#!/bin/sh
# exit when any command fails
set -e

ACTION="Deploy release version with Fastlane"

echo "$ACTION: Start"

bundle exec fastlane android release

echo "$ACTION: Done"