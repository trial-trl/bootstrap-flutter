#!/bin/sh
# exit when any command fails
set -e

ACTION="Rename AppName and BundleId"

echo "$ACTION: Start"

bundle exec fastlane rename "appname:$1" "bundleId:$2"

echo "$ACTION: Done"