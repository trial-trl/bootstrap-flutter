#!/bin/sh
# exit when any command fails
set -e

ACTION="Create keystore file and Play Store JSON key"
DIR="$PWD/android"
PLAY_STORE="$DIR/play-store-credentials.json"
KEYSTORE="$DIR/key.jks"

echo "$ACTION: Start"

echo "$PLAY_STORE_UPLOAD_KEY" | base64 --decode > "$PLAY_STORE"

echo "Created $PLAY_STORE"

echo "$SUPPLY_JSON_KEY_DATA" | base64 --decode > "$KEYSTORE"

echo "Created $KEYSTORE"

echo "$ACTION: Done"