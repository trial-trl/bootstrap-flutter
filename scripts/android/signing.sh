#!/bin/sh
# Writes android/key.properties (and the keystore) from the variables of the
# CI, so the release is signed with the upload key (android/app/build.gradle.kts):
#   ANDROID_KEYSTORE_BASE64   the .jks in base64
#   ANDROID_KEYSTORE_PASSWORD, ANDROID_KEY_ALIAS, ANDROID_KEY_PASSWORD
# Locally, write android/key.properties by hand (android/key.properties.example).
set -e

cd "$(dirname "$0")/../.."

: "${ANDROID_KEYSTORE_BASE64:?missing}"
: "${ANDROID_KEYSTORE_PASSWORD:?missing}"
: "${ANDROID_KEY_ALIAS:?missing}"
: "${ANDROID_KEY_PASSWORD:?missing}"

umask 077
echo "$ANDROID_KEYSTORE_BASE64" | base64 --decode > android/upload-key.jks

cat > android/key.properties << PROPERTIES
storeFile=$PWD/android/upload-key.jks
storePassword=$ANDROID_KEYSTORE_PASSWORD
keyAlias=$ANDROID_KEY_ALIAS
keyPassword=$ANDROID_KEY_PASSWORD
PROPERTIES

echo "Wrote android/key.properties"
