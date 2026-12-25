#!/usr/bin/env bash
# Prepares SSH for deploys. Needs SSH_KEY and DEPLOY_HOST; set KNOWN_HOSTS to pin the host key.
set -euo pipefail
: "${SSH_KEY:?set SSH_KEY}" "${DEPLOY_HOST:?set DEPLOY_HOST}"
install -m 700 -d ~/.ssh
printf '%s\n' "$SSH_KEY" > ~/.ssh/id_ed25519
chmod 600 ~/.ssh/id_ed25519
if [[ -n "${KNOWN_HOSTS:-}" ]]; then
  printf '%s\n' "$KNOWN_HOSTS" >> ~/.ssh/known_hosts
else
  echo "warning: KNOWN_HOSTS not set, trusting host key on first use" >&2
  ssh-keyscan -H "$DEPLOY_HOST" >> ~/.ssh/known_hosts 2>/dev/null
fi
