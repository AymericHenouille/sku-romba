#!/usr/bin/env bash

set -o nounset
set -o pipefail

cd "$(dirname $0)"

echo "Self update..."
git reset --hard
git pull
echo "Self update done."

./server.sh "$@"

