#!/bin/sh
# exit when any command fails
set -e

ACTION="Manage Flutter project version"

echo "$ACTION: Start"

bundle exec fastlane fvm "$1:$2"

echo "$ACTION: Done"