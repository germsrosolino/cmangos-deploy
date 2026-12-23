#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

CORE_REVISION="${CORE_REVISION:-29a81fe5759245cd8b1ec916ffad81340462e737}"
PLAYERBOTS_REVISION="${PLAYERBOTS_REVISION:-f691144fa7e85f4179820f669cb89a376771e97a}"

docker build \
  --progress=plain \
  -f docker/server/Dockerfile \
  --build-arg CMANGOS_EXPANSION=classic \
  --build-arg CMANGOS_CORE_REPOSITORY_URL=https://github.com/germsrosolino/mangos-classic.git \
  --build-arg CMANGOS_CORE_REVISION="$CORE_REVISION" \
  --build-arg CMANGOS_PLAYERBOTS_REPOSITORY_URL=https://github.com/germsrosolino/playerbots.git \
  --build-arg CMANGOS_PLAYERBOTS_REVISION="$PLAYERBOTS_REVISION" \
  --build-arg CMANGOS_FAIL_ON_PATCH_ERROR=1 \
  --build-arg CMANGOS_BUILD_JOBS="${BUILD_JOBS:-4}" \
  --build-arg CMANGOS_BUILD_CACHE_EPOCH="${BUILD_CACHE_EPOCH:-1}" \
  -t "cmangos-server-classic:${CORE_REVISION:0:9}-${PLAYERBOTS_REVISION:0:8}" \
  -t cmangos-server-classic:world-of-jeremy \
  .
