#!/usr/bin/env bash

set -o nounset
set -o pipefail

cd $(dirname $0)

main() {
  local CONTAINER_NAME="$(cat ./config.json | jq -r '.container')"
  if [[ $(docker container inspect $CONTAINER_NAME 2>/dev/null | jq -r '.State.Status') == "running" ]]; then
    docker stop $CONTAINER_NAME
  fi
}

main "$@"
