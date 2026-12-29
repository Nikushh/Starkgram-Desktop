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
bash -n "$ROOT/ci/adopt-legacy-linux-out.sh"
bash -n "$ROOT/ci/prune-legacy-linux-cache.sh"
bash -n "$ROOT/ci/cache-probe-linux.sh"
# Per-platform job graph: build-<platform> must need only its own
# prepare-<platform> (a matrix needs would wait for both platforms);
# release needs both build jobs but publishes whichever succeeded.
for job in cache-probe-linux cache-probe-windows prepare-linux prepare-windows build-linux build-windows release; do
  grep -q "^  $job:" "$ROOT/ci/build-desktop-workflow.yml" || { echo "missing job $job"; exit 1; }
done
grep -q '^    needs: cache-probe-linux$' "$ROOT/ci/build-desktop-workflow.yml"
grep -q '^    needs: cache-probe-windows$' "$ROOT/ci/build-desktop-workflow.yml"
grep -q '^    needs: prepare-linux$' "$ROOT/ci/build-desktop-workflow.yml"
grep -q '^    needs: prepare-windows$' "$ROOT/ci/build-desktop-workflow.yml"
grep -q 'lookup-only: true' "$ROOT/ci/build-desktop-workflow.yml"
grep -q 'allow_cold_cache' "$ROOT/ci/build-desktop-workflow.yml"
grep -q '^    needs: \[build-linux, build-windows\]$' "$ROOT/ci/build-desktop-workflow.yml"
if grep -qE '^  (prepare|build):$|^    needs: (prepare|build)$' "$ROOT/ci/build-desktop-workflow.yml"; then
  echo "old matrix prepare/build job remains; platforms would wait on each other"; exit 1
fi
grep -q 'starkgram3-libs-' "$ROOT/ci/build-desktop-workflow.yml"
grep -q 'starkgram3-out-' "$ROOT/ci/build-desktop-workflow.yml"
# Cache transition guards: legacy GHA blob is import-only, exports go to
# GHCR registry cache; a type=gha export would re-evict Windows.
grep -q -- '--cache-from "type=gha,version=2,scope=starkgram-centos-env"' "$ROOT/ci/prepare-linux-image.sh"
grep -q 'ACTIONS_CACHE_SERVICE_V2=true' "$ROOT/ci/prepare-linux-image.sh"
grep -q 'version=2,scope=starkgram-centos-env' "$ROOT/ci/cache-probe-linux.sh"
# Run #16: runtime env is invisible to run: steps and v2 renamed the
# URL var; both must stay handled or legacy import silently disables.
grep -q 'ACTIONS_RESULTS_URL' "$ROOT/ci/prepare-linux-image.sh"
grep -q 'crazy-max/ghaction-github-runtime' "$ROOT/ci/build-desktop-workflow.yml"
if grep -q -- '--cache-to "type=gha' "$ROOT/ci/prepare-linux-image.sh"; then
  echo "prepare-linux-image.sh must never export to type=gha"; exit 1
fi
grep -q 'centos-final' "$ROOT/ci/prepare-linux-image.sh"
# Cache separation: Linux must SAVE zero Actions cache (GHCR only), so
# the 10GB quota is Windows-only. The one legacy out/ RESTORE is the
# run-#13 transition adoption; it must stay restore-only with the
# starkgram3-out-linux- prefix and the adopt step forcing rebuilds.
if grep -qE 'Checkpoint libraries cache \(Linux|Restore libraries checkpoint \(Linux\)|Checkpoint app out/ cache \(linux' "$ROOT/ci/build-desktop-workflow.yml"; then
  echo "Linux Actions cache save step remains; Linux cache belongs in GHCR"; exit 1
fi
grep -q 'Restore legacy Linux out/ checkpoint (Actions cache, transition)' "$ROOT/ci/build-desktop-workflow.yml"
grep -q 'starkgram3-out-linux-' "$ROOT/ci/build-desktop-workflow.yml"
grep -q 'adopt-legacy-linux-out.sh' "$ROOT/ci/build-desktop-workflow.yml"
grep -q 'prune-legacy-linux-cache.sh duplicate-out' "$ROOT/ci/build-desktop-workflow.yml"
grep -q 'prune-legacy-linux-cache.sh buildkit' "$ROOT/ci/build-desktop-workflow.yml"
grep -q 'prune-legacy-linux-cache.sh out' "$ROOT/ci/build-desktop-workflow.yml"
# Legacy prune must verify the GHCR replacement manifest first.
grep -q 'imagetools inspect "$cache_image:centos-final"' "$ROOT/ci/prune-legacy-linux-cache.sh"
grep -q 'imagetools inspect "$cache_image:linux-out"' "$ROOT/ci/prune-legacy-linux-cache.sh"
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
