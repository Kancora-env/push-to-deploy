#!/usr/bin/env bash
# Checks a running deployment. BASE_URL required; EXPECT_SHA optional (verifies the right build is live).
set -euo pipefail
: "${BASE_URL:?set BASE_URL}"
retries="${RETRIES:-10}"

for i in $(seq 1 "$retries"); do
  if curl -fsS --max-time 5 "$BASE_URL/health" | grep -q '"status":"ok"'; then
    echo "health ok"
    break
  fi
  if [[ "$i" -eq "$retries" ]]; then
    echo "health check failed after $retries attempts" >&2
    exit 1
  fi
  sleep 3
done

if [[ -n "${EXPECT_SHA:-}" ]]; then
  body="$(curl -fsS --max-time 5 "$BASE_URL/version")"
  if ! echo "$body" | grep -q "\"commit\":\"$EXPECT_SHA\""; then
    echo "unexpected version: $body" >&2
    exit 1
  fi
  echo "version ok ($EXPECT_SHA)"
fi
