#!/bin/sh
# exit when any command fails
set -e

ACTION="Install dependencies"

echo "$ACTION: Start"

gem install bundler

bundle install

flutter pub get

rm -rf node_modules

yarn install --frozen-lockfile --ignore-engines

echo "$ACTION: Done"