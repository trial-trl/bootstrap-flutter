#!/bin/sh
# exit when any command fails
set -e

ACTION="Run tests"

echo "$ACTION: Start"

#       list staging files        | extract only the filename | remove .ext
FILES=$(git diff --name-only HEAD | xargs -n1 basename | awk -F'[.]' '{print $1}')

#      echo $FILES | replace ' ' with ' || '
TAGS=$(echo $FILES | sed 's/ / || /g')

flutter test -t "$TAGS" || true

echo "$ACTION: Done"