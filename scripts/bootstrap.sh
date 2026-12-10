#!/bin/sh
# Leaves a fresh clone ready to run (the Dev Container calls it on create):
# the Flutter of .fvmrc, the Node tools, the git hooks, `.env` and the
# generated code.
#   sh scripts/bootstrap.sh
set -e

cd "$(dirname "$0")/.."

if command -v fvm > /dev/null 2>&1; then
    fvm install --skip-pub-get
fi

corepack enable > /dev/null 2>&1 || true
COREPACK_ENABLE_DOWNLOAD_PROMPT=0 yarn install
yarn lefthook install

if [ ! -f .env ]; then
    cp .env.example .env
    echo "Created .env from .env.example"
fi

sh scripts/build/generate.sh
