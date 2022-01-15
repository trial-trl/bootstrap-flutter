#!/bin/sh
# exit when any command fails
set -e

ACTION="Run tests"

echo "$ACTION: Start"

bundle exec fastlane test

echo "$ACTION: Done"