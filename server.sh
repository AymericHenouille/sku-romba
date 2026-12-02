#!/usr/bin/env bash

set -o nounset
set -o pipefail

cd "$(dirname $0)"

main() {
  local CONFIG="$(cat config.json)"
  local REGISTRY=$(echo $CONFIG | jq -r '.registry')
  local IMAGE="$(echo $CONFIG | jq -r '.registry + "/" + .image + ":" + .version')"
  local PORT="$(echo $CONFIG | jq -r '.port')"
  
  local ENGINES="$(cat engines.json)"

  local ENGINE_NAME="$(hostname)"
  local ENGINE_ADDRESS="$(hostname -I | awk '{print $1}')"
  local ENGINE_DEV="$(ip -4 route get 8.8.8.8 2>/dev/null | awk '{
    for (i = 1 ; i <= NF ; i++)
      if ($i == "dev")
        print $(i + 1)
  }')"
  local ENGINE_BROADCAST="$(ip -4 addr show $ENGINE_DEV | awk '/brd/ {
    for (i = 1 ; i <= NF ; i++)
      if ($i == "brd")
        print $(i + 1)
  }')"
  local ENGINE_MAC="$(cat /sys/class/net/$ENGINE_DEV/address | tr '[:lower:]' '[:upper:]')"
  local ENGINE_PORT="9"
  local ENGINES_SCHEMA="$(echo $ENGINES | jq \
    --arg name "$ENGINE_NAME" \
    --arg address "$ENGINE_ADDRESS" \
    --arg broadcast "$ENGINE_BROADCAST" \
    --arg mac "$ENGINE_MAC" \
    --arg port "$ENGINE_PORT" \
    '. += [{ name: $name, address: $address, broadcast: $broadcast, mac: $mac, port: $port | tonumber }]')"

  local CONFIG_PATH=~/.docker/config.json
  
  if [ -e $CONFIG_PATH ]; then
    local AUTH_REGISTRY=$(cat $CONFIG_PATH | jq --arg registry "$REGISTRY" '.auths[$registry]')
    if [[ $AUTH_REGISTRY != "null" ]]; then
      docker pull $IMAGE
      docker run \
        --rm \
        --name sku \
        --network host \
        -e ENGINES_SCHEMA="${ENGINES_SCHEMA}" \
        -e PORT="${PORT}" \
        -d "${IMAGE}"
      exit 0
    fi
  fi

  echo "You need to login the the $REGISTRY registry!"
  exit 1
}

main "$@"

