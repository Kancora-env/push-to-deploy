#!/usr/bin/env bash
# Deploys IMAGE to APP_ENV on a Docker host over SSH.
# If the new version never becomes healthy, the previous image is restored automatically.
set -euo pipefail
: "${DEPLOY_HOST:?}" "${DEPLOY_USER:?}" "${APP_ENV:?}" "${IMAGE:?}"

REMOTE_DIR="/opt/push-to-deploy/${APP_ENV}"
TARGET="${DEPLOY_USER}@${DEPLOY_HOST}"

ssh "$TARGET" "mkdir -p '$REMOTE_DIR'"
scp -q docker-compose.yml "$TARGET:$REMOTE_DIR/docker-compose.yml"

if [[ -n "${GHCR_TOKEN:-}" ]]; then
  printf '%s' "$GHCR_TOKEN" | ssh "$TARGET" "docker login ghcr.io -u '${GHCR_USER:?}' --password-stdin"
fi

ssh "$TARGET" bash -s -- "$REMOTE_DIR" "$IMAGE" "$APP_ENV" <<'REMOTE'
set -euo pipefail
dir="$1"; new="$2"; export APP_ENV="$3"
cd "$dir"
if [[ -f .current ]]; then cp .current .previous; fi
if IMAGE="$new" docker compose up -d --wait --wait-timeout 60; then
  echo "$new" > .current
  echo "deployed $new"
else
  echo "new version unhealthy" >&2
  if [[ -f .previous ]]; then
    IMAGE="$(cat .previous)" docker compose up -d --wait --wait-timeout 60
    echo "restored $(cat .previous)" >&2
  fi
  exit 1
fi
REMOTE
