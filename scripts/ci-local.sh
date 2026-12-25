#!/usr/bin/env bash
# Runs the pipeline gates locally and records timing. Missing tools are reported as SKIP, never as PASS.
set -uo pipefail
cd "$(dirname "$0")/.."
out="${EVIDENCE_DIR:-evidence}"
mkdir -p "$out"
: > "$out/summary.tsv"
failed=0
total_start=$(date +%s%N)

stage() {
  local name="$1"; shift
  local start status
  start=$(date +%s%N)
  if "$@" > "$out/$name.log" 2>&1; then status=PASS; else status=FAIL; failed=1; fi
  printf '%s\t%s\t%s\n' "$name" "$status" $(( ($(date +%s%N) - start) / 1000000 )) | tee -a "$out/summary.tsv"
}
skip() { printf '%s\tSKIP\t0\n' "$1" | tee -a "$out/summary.tsv"; echo "tool not installed" > "$out/$1.log"; }

smoke() {
  PORT=3917 GIT_SHA=local node src/server.js & local pid=$!
  sleep 1
  BASE_URL=http://127.0.0.1:3917 EXPECT_SHA=local RETRIES=3 scripts/smoke-test.sh
  local rc=$?
  kill "$pid"
  return $rc
}

stage test npm test
if command -v gitleaks >/dev/null; then stage secrets gitleaks detect --no-git --source . --config .gitleaks.toml --redact --verbose --no-color --exit-code 1 --no-banner; else skip secrets; fi
if command -v semgrep  >/dev/null; then stage sast semgrep scan --config .semgrep/ --error --metrics=off --quiet src test; else skip sast; fi
stage deps npm audit --audit-level=high
stage smoke smoke

printf 'total\t%s\t%s\n' "$([[ $failed -eq 0 ]] && echo PASS || echo FAIL)" $(( ($(date +%s%N) - total_start) / 1000000 )) | tee -a "$out/summary.tsv"
exit $failed
