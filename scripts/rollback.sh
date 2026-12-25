#!/usr/bin/env bash
# One-step rollback to the previously deployed image.
set -euo pipefail
: "${DEPLOY_HOST:?}" "${DEPLOY_USER:?}" "${APP_ENV:?}"

REMOTE_DIR="/opt/push-to-deploy/${APP_ENV}"
TARGET="${DEPLOY_USER}@${DEPLOY_HOST}"

ssh "$TARGET" bash -s -- "$REMOTE_DIR" "$APP_ENV" <<'REMOTE'
set -euo pipefail
cd "$1"; export APP_ENV="$2"
if [[ ! -f .previous ]]; then echo "no previous release recorded" >&2; exit 1; fi
target="$(cat .previous)"; current="$(cat .current)"
IMAGE="$target" docker compose up -d --wait --wait-timeout 60
echo "$target" > .current
echo "$current" > .previous
echo "rolled back to $target"
REMOTE
