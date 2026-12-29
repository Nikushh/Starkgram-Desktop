#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if grep -RIlE '(api_hash|API_HASH|private_key|BEGIN [A-Z ]*PRIVATE KEY|ghp_[A-Za-z0-9]{20,})[[:space:]]*[:=][[:space:]]*[^$<{"[:space:]]' "$ROOT" --exclude-dir=.git --exclude=check.sh >/tmp/starkgram-secret-hits.txt; then
  echo "Possible secret assignments in:"; cat /tmp/starkgram-secret-hits.txt; exit 1
fi
python3 -m json.tool "$ROOT/upstream.json" >/dev/null
bash -n "$ROOT/scripts/fetch-upstream.sh"
bash -n "$ROOT/ci/prune-checkpoints.sh"
WF="$ROOT/ci/build-desktop-workflow.yml"
for job in cache-probe-windows prepare-windows build-windows release; do grep -q "^  $job:" "$WF" || { echo "missing job $job"; exit 1; }; done
if grep -qiE '^  (cache-probe-linux|prepare-linux|build-linux):|ubuntu-latest.*platform: linux|ghcr|prune-legacy|linux-out-checkpoint|adopt-legacy' "$WF"; then echo "Linux/GHCR step remains in Windows workflow"; exit 1; fi
grep -q '^    needs: cache-probe-windows$' "$WF"
grep -q '^    needs: prepare-windows$' "$WF"
grep -q '^    needs: \[build-windows\]$' "$WF"
grep -q 'lookup-only: true' "$WF"
grep -q 'allow_cold_cache' "$WF"
grep -q 'starkgram3-libs-windows-' "$WF"
grep -q 'starkgram3-out-windows-' "$WF"
grep -q 'starkgram-desktop-build-' "$WF"
grep -q 'windows.exe' "$WF"
# Patch 0026: enum value is AyuUserpic in lib_ui submodule (internal,
# not visible); StarkgramUserpic does not exist there.
test "$(grep -c 'ImageRoundRadius::AyuUserpic' "$ROOT/patches/0026-starkgram-userpic-radius-enum-fix.patch")" -ge 7
if grep -q '+.*ImageRoundRadius::StarkgramUserpic' "$ROOT/patches/0026-starkgram-userpic-radius-enum-fix.patch"; then
  echo "patch 0026 reintroduces nonexistent enum value"; exit 1
fi
# Patch numbers must be unique: two 0026 patches apply in name order and
# the second one's context was written against a different tree.
dupes="$(ls "$ROOT"/patches/*.patch | sed 's/.*\///;s/-.*//' | sort | uniq -d)"
if [ -n "$dupes" ]; then echo "duplicate patch numbers: $dupes"; exit 1; fi
# Every patch must parse: corrupt hunk counts fail all jobs at apply time.
for patch in "$ROOT"/patches/*.patch; do
  git apply --numstat "$patch" >/dev/null || { echo "corrupt patch: $patch"; exit 1; }
done
echo "Starkgram Desktop scaffold checks passed"
