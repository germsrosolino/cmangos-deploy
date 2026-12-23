#!/usr/bin/env bash

set -euo pipefail

cd "$(dirname "$0")/.."

CORE_REVISION="${CORE_REVISION:-c4acb55ebd714e7358c9ae2008ce955b87d947e7}"
PLAYERBOTS_REVISION="${PLAYERBOTS_REVISION:-fb49b4e6cc18009d2d8bba257f7e955acb5ecf07}"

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
