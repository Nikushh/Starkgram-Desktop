#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# Secret scan: filenames only, never print matching lines.
if grep -RIlE '(api_hash|API_HASH|private_key|BEGIN [A-Z ]*PRIVATE KEY|ghp_[A-Za-z0-9]{20,})[[:space:]]*[:=][[:space:]]*[^$<{"[:space:]]' "$ROOT" --exclude-dir=.git --exclude=check.sh >/tmp/starkgram-secret-hits.txt; then
  echo "Possible secret assignments in:"; cat /tmp/starkgram-secret-hits.txt; exit 1
fi
python3 -m json.tool "$ROOT/upstream.json" >/dev/null
bash -n "$ROOT/scripts/fetch-upstream.sh"
bash -n "$ROOT/ci/run-sliced.sh"
bash -n "$ROOT/ci/prepare-linux-image.sh"
bash -n "$ROOT/ci/prune-checkpoints.sh"
grep -q 'prepare:' "$ROOT/ci/build-desktop-workflow.yml"
grep -q 'starkgram3-libs-' "$ROOT/ci/build-desktop-workflow.yml"
grep -q 'starkgram3-out-' "$ROOT/ci/build-desktop-workflow.yml"
# Cache transition guards: legacy GHA blob is import-only, exports go to
# GHCR registry cache; a type=gha export would re-evict Windows.
grep -q -- '--cache-from "type=gha,scope=starkgram-centos-env"' "$ROOT/ci/prepare-linux-image.sh"
if grep -q -- '--cache-to "type=gha' "$ROOT/ci/prepare-linux-image.sh"; then
  echo "prepare-linux-image.sh must never export to type=gha"; exit 1
fi
grep -q 'centos-final' "$ROOT/ci/prepare-linux-image.sh"
echo "Starkgram Desktop scaffold checks passed"
