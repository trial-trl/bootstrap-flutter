#!/bin/sh
# The two files drift needs on the web, in the versions of pubspec.lock:
# web/sqlite3.wasm (package sqlite3) and web/drift_worker.js (package drift).
# Run it again after upgrading drift or sqlite3; both files are versioned.
#   sh scripts/build/drift_web.sh
set -e

cd "$(dirname "$0")/../.."

locked() {
    awk -v name="$1" '
        $0 ~ "^  " name ":$" { found = 1 }
        found && /version:/ { gsub(/"/, "", $2); print $2; exit }
    ' pubspec.lock
}

sqlite3=$(locked sqlite3)
drift=$(locked drift)

if [ -z "$sqlite3" ] || [ -z "$drift" ]; then
    echo "sqlite3 or drift not found in pubspec.lock: run flutter pub get" >&2
    exit 1
fi

base="https://github.com/simolus3/sqlite3.dart/releases/download"
curl -fsSL -o web/sqlite3.wasm "$base/sqlite3-$sqlite3/sqlite3.wasm"
echo "web/sqlite3.wasm: sqlite3 $sqlite3"

base="https://github.com/simolus3/drift/releases/download"
curl -fsSL -o web/drift_worker.js "$base/drift-$drift/drift_worker.js"
echo "web/drift_worker.js: drift $drift"
