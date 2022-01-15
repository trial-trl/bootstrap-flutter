#!/bin/sh
# exit when any command fails
set -e

CHANNEL=$(git branch --show-current)

ACTION="Release on channel $CHANNEL"

function release {
  yarn standard-version -a
}

function pre-release {
  yarn standard-version -a --prerelease "$1" "$2"
}

echo "$ACTION: Start"

if  [ "$CHANNEL" == "main" ] || [ "$CHANNEL" == "master" ]; then
    release "$RELEASE_ARGS"
elif [ "$CHANNEL" == "develop" ]; then
    pre-release internal "$RELEASE_ARGS"
else
    pre-release "$CHANNEL" "$RELEASE_ARGS"
fi

git push --follow-tags

echo "$ACTION: Done"