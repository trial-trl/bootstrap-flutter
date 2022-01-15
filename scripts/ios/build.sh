#!/bin/sh
# exit when any command fails
set -e

ACTION="Build Android production"

echo "$ACTION: Start"

sh ./scripts/generate-api.sh

flutter clean

flutter build ios --release --no-codesign

echo "$ACTION: Done"