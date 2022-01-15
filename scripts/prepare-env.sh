#!/bin/sh
# exit when any command fails
set -e

ACTION="Prepare environment"
FILE="$PWD/.env"

echo "$ACTION: Start"

echo "
VAR1=$VAR1
" > "$FILE"

echo "Created $FILE"

echo "$ACTION: Done"