#!/usr/bin/env bash
# Short mandatory cache-hit probe (minutes, no checkpoint downloads).
# Proves before any long build: (1) legacy BuildKit GHA cache really
# imports (type=gha,version=2 -- run #17 missed because v2 was not
# forced) and/or GHCR centos-final imports, (2) Linux out/ exists in
# GHCR or as the legacy Actions slice. Any miss exits 1 so the long
# build never starts cold by accident.
set -uo pipefail
cache_image="$(printf '%s' "${CACHE_IMAGE:-ghcr.io/${GITHUB_REPOSITORY:-nikushh/starkgram-desktop}-cache}" | tr '[:upper:]' '[:lower:]')"
echo "=== Cache inventory (matching keys only) ==="
gh cache list --limit 1000 --json key,sizeInBytes,createdAt \
  --jq '.[] | select(.key|test("^(index-starkgram-centos-env-|buildkit-blob-|starkgram3-(out-linux|libs-windows)-)")) | "\(.key) \(.sizeInBytes) \(.createdAt)"' \
  2>/dev/null | sort | tail -30 || echo "gh cache list unavailable"
for v in ACTIONS_RUNTIME_TOKEN ACTIONS_RESULTS_URL ACTIONS_CACHE_URL ACTIONS_CACHE_SERVICE_V2; do
  if [ -n "${!v:-}" ]; then echo "cache env $v: present"; else echo "cache env $v: MISSING"; fi
done
[ -n "${ACTIONS_RESULTS_URL:-}" ] && export ACTIONS_CACHE_SERVICE_V2=true
docker buildx create --use --name starkgram-probe >/dev/null 2>&1 || docker buildx use starkgram-probe
ctx="$RUNNER_TEMP/cache-probe-ctx"; rm -rf "$ctx"; mkdir -p "$ctx"
printf 'FROM scratch\nCOPY probe /probe\n' > "$ctx/Dockerfile"; echo probe > "$ctx/probe"
probe_import() { # $1 label, $2 cache-from value
  local log="$RUNNER_TEMP/cache-probe-$1.log"
  echo "=== Probe import: $1 ($2) ==="
  timeout 8m docker buildx build --progress=plain --cache-from "$2" \
    --output type=cacheonly "$ctx" >"$log" 2>&1
  local rc=$?
  grep -iE 'importing cache|CACHED|cache.*not found|failed to import' "$log" | head -20 || true
  if grep -qiE 'importing cache manifest|importing cache layers' "$log"; then
    echo "PROBE HIT: $1 cache import found"; return 0
  fi
  echo "PROBE MISS: $1 (buildx rc=$rc, no importing-cache line)"
  tail -15 "$log"; return 1
}
libs_hit=0
if [ -n "${ACTIONS_RUNTIME_TOKEN:-}" ] && [ -n "${ACTIONS_RESULTS_URL:-}" ]; then
  probe_import legacy-gha "type=gha,version=2,scope=starkgram-centos-env" && libs_hit=1
else
  echo "PROBE MISS: legacy GHA runtime env not exposed"
fi
if docker buildx imagetools inspect "$cache_image:centos-final" >/dev/null 2>&1; then
  echo "GHCR centos-final manifest: present"
  probe_import ghcr-centos-final "type=registry,ref=$cache_image:centos-final" && libs_hit=1
else
  echo "GHCR centos-final manifest: absent (expected before transition completes)"
fi
out_hit=0
if docker buildx imagetools inspect "$cache_image:linux-out" >/dev/null 2>&1; then
  echo "GHCR linux-out manifest: present"; out_hit=1
else
  echo "GHCR linux-out manifest: absent"
fi
if [ -n "${LEGACY_OUT_MATCHED_KEY:-}" ]; then
  echo "Legacy Linux out/ slice matched: $LEGACY_OUT_MATCHED_KEY"; out_hit=1
else
  echo "Legacy Linux out/ slice: no restore-keys match"
fi
fail=0
[ "$libs_hit" = 1 ] || { echo "CACHE MISS: Linux libraries (legacy GHA and GHCR centos-final both miss)"; fail=1; }
[ "$out_hit" = 1 ] || { echo "CACHE MISS: Linux out/ (GHCR linux-out and legacy slice both miss)"; fail=1; }
[ "$fail" = 0 ] && echo "CACHE PROBE PASSED: Linux libraries + out/ hits verified"
exit "$fail"
