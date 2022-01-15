#!/bin/sh
# exit when any command fails
set -e

ACTION="Prepare Play Store properties"
DIR="$PWD/android"
FILE="$DIR/key.properties"

echo "$ACTION: Start"

echo "
storePassword=$SIGNING_KEYSTORE_PASSWORD
keyPassword=$SIGNING_KEY_PASSWORD
keyAlias=$SIGNING_KEY_ALIAS
storeFile=$DIR/key.jks
" > "$FILE"

echo "Created $FILE"

echo "$ACTION: Done"