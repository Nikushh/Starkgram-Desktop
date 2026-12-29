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
bash -n "$ROOT/ci/linux-out-checkpoint.sh"
# Per-platform job graph: build-<platform> must need only its own
# prepare-<platform> (a matrix needs would wait for both platforms);
# release needs both build jobs but publishes whichever succeeded.
for job in prepare-linux prepare-windows build-linux build-windows release; do
  grep -q "^  $job:" "$ROOT/ci/build-desktop-workflow.yml" || { echo "missing job $job"; exit 1; }
done
grep -q '^    needs: prepare-linux$' "$ROOT/ci/build-desktop-workflow.yml"
grep -q '^    needs: prepare-windows$' "$ROOT/ci/build-desktop-workflow.yml"
grep -q '^    needs: \[build-linux, build-windows\]$' "$ROOT/ci/build-desktop-workflow.yml"
if grep -qE '^  (prepare|build):$|^    needs: (prepare|build)$' "$ROOT/ci/build-desktop-workflow.yml"; then
  echo "old matrix prepare/build job remains; platforms would wait on each other"; exit 1
fi
grep -q 'starkgram3-libs-' "$ROOT/ci/build-desktop-workflow.yml"
grep -q 'starkgram3-out-' "$ROOT/ci/build-desktop-workflow.yml"
# Cache transition guards: legacy GHA blob is import-only, exports go to
# GHCR registry cache; a type=gha export would re-evict Windows.
grep -q -- '--cache-from "type=gha,scope=starkgram-centos-env"' "$ROOT/ci/prepare-linux-image.sh"
if grep -q -- '--cache-to "type=gha' "$ROOT/ci/prepare-linux-image.sh"; then
  echo "prepare-linux-image.sh must never export to type=gha"; exit 1
fi
grep -q 'centos-final' "$ROOT/ci/prepare-linux-image.sh"
# Cache separation: Linux must use ZERO Actions cache (GHCR only), so the
# 10GB quota is Windows-only. No Linux cache step may remain.
if grep -qE 'Checkpoint libraries cache \(Linux|Restore libraries checkpoint \(Linux\)|Checkpoint app out/ cache \(linux' "$ROOT/ci/build-desktop-workflow.yml"; then
  echo "Linux Actions cache step remains; Linux cache belongs in GHCR"; exit 1
fi
grep -q 'linux-out-checkpoint.sh save' "$ROOT/ci/build-desktop-workflow.yml"
grep -q 'linux-out-checkpoint.sh restore' "$ROOT/ci/build-desktop-workflow.yml"
# Release publishes whichever platform succeeded, not only both.
grep -q "needs.build-linux.result == 'success' || needs.build-windows.result == 'success'" "$ROOT/ci/build-desktop-workflow.yml"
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
